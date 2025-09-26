use anyhow::{anyhow, Context, Result};
use clap::{Parser, Subcommand};
use env_logger::Env;
use log::{error, info, warn};
use serde::{Deserialize, Serialize};
use serde_json::json;
use std::fs::{self, File, OpenOptions};
use std::io::{BufWriter, Read, Write};
use std::path::Path;
use std::process::Command;
use chrono::{DateTime, Utc};
use rand::RngCore;

#[derive(Parser, Debug)]
#[command(name = "rust-wipe", version, about = "Secure data wiping engine (NIST/DoD)")]
struct Cli {
    #[command(subcommand)]
    command: Commands,
}

#[derive(Subcommand, Debug)]
enum Commands {
    /// Detect devices and storage layout
    Detect,
    /// Interactive menu for selecting a device to wipe (for bootable ISO usage)
    Menu,
    /// Perform a secure wipe (dangerous!)
    Wipe {
        /// Target device or file path (use --dry-run with a regular file for safe testing)
        #[arg(long)]
        target: String,
        /// Algorithm: nist-clear | dod-5220 | crypto-erase (crypto-erase not implemented)
        #[arg(long, default_value = "nist-clear")]
        algorithm: String,
        /// Safe mode: operate on a regular file instead of a block device
        #[arg(long, default_value_t = false)]
        dry_run: bool,
        /// Enable destructive device wipe on raw devices (requires --confirm-target and --bytes)
        #[arg(long, default_value_t = false)]
        device_wipe: bool,
        /// Exact string of target to confirm destructive wipe (must match --target)
        #[arg(long)]
        confirm_target: Option<String>,
        /// Number of bytes to overwrite on the target device (required for --device-wipe)
        #[arg(long)]
        bytes: Option<u64>,
        /// Acknowledge you understand this is destructive (required for --device-wipe)
        #[arg(long, default_value_t = false)]
        i_understand_destruction: bool,
    },
    /// Execute drive secure erase / sanitize where available (dangerous!)
    SecureErase {
        /// Target device path
        #[arg(long)]
        target: String,
        /// Exact string of target to confirm destructive operation (must match --target)
        #[arg(long)]
        confirm_target: String,
        /// Acknowledge you understand this is destructive
        #[arg(long, default_value_t = false)]
        i_understand_destruction: bool,
    },
    /// HPA/DCO discovery and gated removal (Linux-only removal for now)
    HpaDco {
        #[command(subcommand)]
        action: HpaDcoAction,
    },
    /// Generate a PDF certificate from a JSON log via local API
    Cert {
        /// Path to JSON log
        #[arg(long)]
        log: String,
        /// Output PDF path
        #[arg(long, default_value = "certificate.pdf")]
        output: String,
        /// API base URL (defaults to http://localhost:4000)
        #[arg(long, default_value = "http://localhost:4000")]
        api: String,
    },
}

#[derive(Subcommand, Debug)]
enum HpaDcoAction {
    /// Detect HPA/DCO info for a device
    Detect { #[arg(long)] target: String },
    /// Remove HPA/DCO (Linux only via hdparm; dangerous!)
    Remove { #[arg(long)] target: String, #[arg(long)] confirm_target: String, #[arg(long, default_value_t=false)] i_understand_destruction: bool },
}

#[derive(Debug, Deserialize, Serialize)]
struct PhysicalDisk {
    #[serde(rename = "FriendlyName")]
    friendly_name: Option<String>,
    #[serde(rename = "SerialNumber")]
    serial_number: Option<String>,
    #[serde(rename = "MediaType")]
    media_type: Option<String>,
    #[serde(rename = "Size")]
    size: Option<u64>,
    #[serde(rename = "HealthStatus")]
    health_status: Option<String>,
    #[serde(rename = "BusType")]
    bus_type: Option<String>,
}

#[derive(Debug, Deserialize, Serialize)]
struct WipeLog {
    target: String,
    algorithm: String,
    mode: String, // dry-run | device
    bytes_written: u64,
    started_at: DateTime<Utc>,
    finished_at: DateTime<Utc>,
    status: String,
}

fn main() -> Result<()> {
    env_logger::Builder::from_env(Env::default().default_filter_or("info")).init();
    let cli = Cli::parse();

    match cli.command {
        Commands::Detect => {
            detect_devices()?;
        }
        Commands::Menu => {
            menu()?;
        }
        Commands::Wipe { target, algorithm, dry_run, device_wipe, confirm_target, bytes, i_understand_destruction } => {
            warn!("Requested wipe: target={}, algorithm={}, dry_run={}, device_wipe={}", target, algorithm, dry_run, device_wipe);
            if dry_run {
                let log = wipe_file_zeroes(&target, &algorithm).with_context(|| "dry-run file wipe failed")?;
                let log_path = format!("{}.wipe.json", &target);
                fs::write(&log_path, serde_json::to_vec_pretty(&log)?)?;
                info!("Dry-run complete. Log written to {}", log_path);
            } else if device_wipe {
                // Safety gates
                if !i_understand_destruction {
                    return Err(anyhow!("--i-understand-destruction is required for device wipe"));
                }
                if confirm_target.as_deref() != Some(&target) {
                    return Err(anyhow!("--confirm-target must exactly match --target"));
                }
                let mut total_bytes = match bytes {
                    Some(b) => b,
                    None => match get_device_size_bytes(&target) {
                        Ok(sz) => { info!("Auto-detected device size: {} bytes", sz); sz },
                        Err(_) => return Err(anyhow!("Unable to auto-detect device size; provide --bytes")),
                    },
                };
                if total_bytes < 1024 * 1024 { warn!("--bytes is very small ({}). Are you sure?", total_bytes); }

                let log = if algorithm == "nist-purge" {
                    purge_device(&target, total_bytes).with_context(|| "nist-purge failed")?
                } else {
                    wipe_device_patterns(&target, &algorithm, total_bytes).with_context(|| "device wipe failed")?
                };
                let log_path = format!("{}.wipe.json", &target.replace(['\\', '/', ':'], "_"));
                fs::write(&log_path, serde_json::to_vec_pretty(&log)?)?;
                info!("Device wipe complete. Log written to {}", log_path);
            } else {
                return Err(anyhow!("Refusing to perform destructive device wipe without --dry-run or --device-wipe flags"));
            }
        }
        Commands::SecureErase { target, confirm_target, i_understand_destruction } => {
            if !i_understand_destruction { return Err(anyhow!("--i-understand-destruction is required")); }
            if confirm_target != target { return Err(anyhow!("--confirm-target must exactly match --target")); }
            secure_erase(&target)?;
            info!("Secure erase invoked for {}. Check system logs/output for details.", target);
        }
        Commands::HpaDco { action } => {
            match action {
                HpaDcoAction::Detect { target } => { hpa_dco_detect(&target)?; }
                HpaDcoAction::Remove { target, confirm_target, i_understand_destruction } => {
                    if !i_understand_destruction { return Err(anyhow!("--i-understand-destruction is required")); }
                    if confirm_target != target { return Err(anyhow!("--confirm-target must exactly match --target")); }
                    hpa_dco_remove(&target)?;
                }
            }
        }
        Commands::Cert { log, output, api } => {
            info!("Generating certificate from {} -> {} via {}", log, output, api);
            let mut f = File::open(&log).with_context(|| format!("cannot open log: {}", log))?;
            let mut buf = String::new();
            f.read_to_string(&mut buf)?;
            let value: serde_json::Value = serde_json::from_str(&buf).with_context(|| "invalid JSON log")?;
            match generate_pdf_via_api(&api, &value, &output) {
                Ok(_) => info!("PDF written to {}", output),
                Err(e) => {
                    error!("PDF generation failed: {}", e);
                    let fallback = output.replace(".pdf", ".json");
                    fs::write(&fallback, serde_json::to_vec_pretty(&value)?)?;
                    warn!("Wrote JSON fallback to {}", fallback);
                }
            }
        }
    }

    Ok(())
}

fn detect_devices() -> Result<()> {
    if cfg!(target_os = "windows") {
        let ps = "Get-PhysicalDisk | Select-Object FriendlyName,SerialNumber,MediaType,Size,HealthStatus,BusType | ConvertTo-Json -Depth 4";
        let output = Command::new("powershell")
            .args(["-NoProfile", "-Command", ps])
            .output()
            .with_context(|| "failed to execute PowerShell (Get-PhysicalDisk)")?;
        if !output.status.success() {
            return Err(anyhow!("PowerShell command failed: {}", String::from_utf8_lossy(&output.stderr)));
        }
        let stdout = String::from_utf8_lossy(&output.stdout);
        let v: serde_json::Value = serde_json::from_str(&stdout)
            .with_context(|| format!("unexpected JSON from Get-PhysicalDisk: {}", stdout))?;
        let disks: Vec<PhysicalDisk> = if v.is_array() { serde_json::from_value(v)? } else { vec![serde_json::from_value(v)?] };
        println!("{}", serde_json::to_string_pretty(&disks)?);
        info!("Detected {} disk(s)", disks.len());
    } else if cfg!(target_os = "linux") {
        let output = Command::new("/bin/sh")
            .args(["-c", "lsblk -J -o NAME,TYPE,SIZE,MODEL,SERIAL,TRAN,ROTA"])
            .output()
            .with_context(|| "failed to execute lsblk")?;
        if !output.status.success() { return Err(anyhow!("lsblk failed: {}", String::from_utf8_lossy(&output.stderr))); }
        let stdout = String::from_utf8_lossy(&output.stdout);
        println!("{}", stdout);
    } else if cfg!(target_os = "macos") {
        let output = Command::new("/bin/sh")
            .args(["-c", "diskutil list"])
            .output()
            .with_context(|| "failed to execute diskutil list")?;
        if !output.status.success() { return Err(anyhow!("diskutil failed: {}", String::from_utf8_lossy(&output.stderr))); }
        let stdout = String::from_utf8_lossy(&output.stdout);
        let json = json!({ "raw_output": stdout });
        println!("{}", serde_json::to_string_pretty(&json)?);
    } else {
        warn!("Detect not implemented for this OS");
    }
    Ok(())
}

fn wipe_file_zeroes(target: &str, algorithm: &str) -> Result<WipeLog> {
    let path = Path::new(target);
    if !path.is_file() {
        return Err(anyhow!("--dry-run requires target to be a regular file"));
    }
    let meta = fs::metadata(path)?;
    let len = meta.len();
    let started = Utc::now();

    let mut file = OpenOptions::new().read(true).write(true).open(path)?;
    let mut writer = BufWriter::new(&mut file);
    let chunk_size: usize = 8 * 1024 * 1024; // 8 MiB
    let mut remaining = len;
    let zeros = vec![0u8; chunk_size.min(len as usize)];
    while remaining > 0 {
        let to_write = std::cmp::min(remaining, zeros.len() as u64) as usize;
        writer.write_all(&zeros[..to_write])?;
        remaining -= to_write as u64;
    }
    writer.flush()?;

    let finished = Utc::now();
    Ok(WipeLog {
        target: target.to_string(),
        algorithm: algorithm.to_string(),
        mode: "dry-run".to_string(),
        bytes_written: len,
        started_at: started,
        finished_at: finished,
        status: "success".to_string(),
    })
}

fn write_pattern(mut writer: &mut BufWriter<&mut File>, mut remaining: u64, pattern: &[u8]) -> Result<u64> {
    let mut total = 0u64;
    while remaining > 0 {
        let n = std::cmp::min(remaining, pattern.len() as u64) as usize;
        writer.write_all(&pattern[..n])?;
        remaining -= n as u64;
        total += n as u64;
    }
    Ok(total)
}

fn write_random(mut writer: &mut BufWriter<&mut File>, mut remaining: u64, chunk_size: usize) -> Result<u64> {
    let mut total = 0u64;
    let mut rng = rand::thread_rng();
    let mut buf = vec![0u8; chunk_size];
    while remaining > 0 {
        let n = std::cmp::min(remaining, buf.len() as u64) as usize;
        rng.fill_bytes(&mut buf[..n]);
        writer.write_all(&buf[..n])?;
        remaining -= n as u64;
        total += n as u64;
    }
    Ok(total)
}

fn wipe_device_patterns(target: &str, algorithm: &str, bytes: u64) -> Result<WipeLog> {
    let started = Utc::now();
    let mut file = OpenOptions::new().read(true).write(true).open(target)
        .with_context(|| format!("failed to open {} for writing (run as admin/root and ensure path is correct)", target))?;
    let mut writer = BufWriter::new(&mut file);
    let chunk_size: usize = 8 * 1024 * 1024; // 8 MiB
    let mut written = 0u64;

    match algorithm {
        "nist-clear" => {
            let zeros = vec![0u8; chunk_size];
            written += write_pattern(&mut writer, bytes, &zeros)?;
        }
        "dod-5220" => {
            let ones = vec![0xFFu8; chunk_size];
            let zeros = vec![0x00u8; chunk_size];
            written += write_pattern(&mut writer, bytes, &ones)?;
            writer.flush()?;
            written += write_pattern(&mut writer, bytes, &zeros)?;
            writer.flush()?;
            written += write_random(&mut writer, bytes, chunk_size)?;
        }
        other => return Err(anyhow!("algorithm '{}' not implemented", other)),
    }

    writer.flush()?;
    let finished = Utc::now();
    Ok(WipeLog {
        target: target.to_string(),
        algorithm: algorithm.to_string(),
        mode: "device".to_string(),
        bytes_written: written,
        started_at: started,
        finished_at: finished,
        status: "success".to_string(),
    })
}

fn get_device_size_bytes(target: &str) -> Result<u64> {
    if cfg!(target_os = "windows") {
        let ps = r#"
        Get-WmiObject Win32_DiskDrive | Select-Object DeviceID, Size | ConvertTo-Json -Depth 4
        "#;
        let output = Command::new("powershell")
            .args(["-NoProfile", "-Command", ps])
            .output()
            .with_context(|| "failed to query Win32_DiskDrive")?;
        if !output.status.success() { return Err(anyhow!("WMI query failed: {}", String::from_utf8_lossy(&output.stderr))); }
        let stdout = String::from_utf8_lossy(&output.stdout);
        let v: serde_json::Value = serde_json::from_str(&stdout).with_context(|| "invalid JSON from WMI")?;
        let arr = if v.is_array() { v } else { serde_json::Value::Array(vec![v]) };
        let tnorm = target.to_ascii_lowercase();
        for item in arr.as_array().unwrap() {
            let did = item.get("DeviceID").and_then(|x| x.as_str()).unwrap_or("").to_ascii_lowercase();
            if did == tnorm {
                if let Some(sz) = item.get("Size").and_then(|x| x.as_str()).or_else(|| item.get("Size").and_then(|x| x.as_u64().map(|n| n.to_string())).as_deref()) {
                    if let Ok(n) = sz.parse::<u64>() { return Ok(n); }
                }
            }
        }
        Err(anyhow!("device not found in Win32_DiskDrive for target {}", target))
    } else if cfg!(target_os = "linux") {
        let cmd = format!("blockdev --getsize64 {}", shell_escape(target));
        let output = Command::new("/bin/sh").args(["-c", &cmd]).output().with_context(|| "failed to run blockdev")?;
        if !output.status.success() { return Err(anyhow!("blockdev failed: {}", String::from_utf8_lossy(&output.stderr))); }
        let s = String::from_utf8_lossy(&output.stdout).trim().to_string();
        let n: u64 = s.parse().with_context(|| format!("cannot parse size: {}", s))?;
        Ok(n)
    } else if cfg!(target_os = "macos") {
        let cmd = format!("diskutil info {} | awk -F: '/^ *Disk Size/ {print $2}'", shell_escape(target));
        let output = Command::new("/bin/sh").args(["-c", &cmd]).output().with_context(|| "failed to run diskutil info")?;
        if !output.status.success() { return Err(anyhow!("diskutil info failed: {}", String::from_utf8_lossy(&output.stderr))); }
        let s = String::from_utf8_lossy(&output.stdout);
        // Expect something like: "  500.1 GB (500107862016 Bytes)"
        let bytes = s.split('(').nth(1).and_then(|x| x.split(' ').next()).and_then(|x| x.parse::<u64>().ok())
            .ok_or_else(|| anyhow!("unable to parse bytes from: {}", s))?;
        Ok(bytes)
    } else {
        Err(anyhow!("device size detection not supported on this OS"))
    }
}

fn shell_escape(s: &str) -> String { s.replace("'", "'\\''") }

fn purge_device(target: &str, bytes: u64) -> Result<WipeLog> {
    if cfg!(target_os = "linux") {
        // Use blkdiscard to discard all blocks (SSD/NVMe friendly). Requires root and that the device supports discard.
        let cmd = format!("blkdiscard -f {}", shell_escape(target));
        let output = Command::new("/bin/sh").args(["-c", &cmd]).output().with_context(|| "failed to run blkdiscard")?;
        if !output.status.success() { return Err(anyhow!("blkdiscard failed: {}", String::from_utf8_lossy(&output.stderr))); }
        let now = Utc::now();
        return Ok(WipeLog { target: target.to_string(), algorithm: "nist-purge".to_string(), mode: "device".to_string(), bytes_written: bytes, started_at: now, finished_at: now, status: "success".to_string() });
    } else {
        Err(anyhow!("nist-purge not implemented on this OS"))
    }
}

fn secure_erase(target: &str) -> Result<()> {
    if cfg!(target_os = "linux") {
        // Try NVMe sanitize first (ignore failure)
        let _ = Command::new("/bin/sh").args(["-c", &format!("nvme sanitize {} -a1 -n1 -N", shell_escape(target))]).output();
        // SATA secure erase via hdparm (sets a temporary password 'rustwipe')
        let cmds = vec![
            format!("hdparm --user-master u --security-set-pass rustwipe {}", shell_escape(target)),
            format!("hdparm --security-erase rustwipe {}", shell_escape(target)),
        ];
        for c in cmds { let _ = Command::new("/bin/sh").args(["-c", &c]).status(); }
        Ok(())
    } else if cfg!(target_os = "macos") {
        // diskutil secureErase 0 erases the entire disk (dangerous); requires proper target and privileges.n        let cmd = format!("diskutil secureErase 0 {}", shell_escape(target));
        let output = Command::new("/bin/sh").args(["-c", &cmd]).output().with_context(|| "failed to run diskutil secureErase")?;
        if !output.status.success() { return Err(anyhow!("secureErase failed: {}", String::from_utf8_lossy(&output.stderr))); }
        Ok(())
    } else if cfg!(target_os = "windows") {
        windows_secure_erase(target)
    } else {
        Err(anyhow!("Secure erase not supported on this OS"))
    }
}

#[cfg(target_os = "windows")]
fn windows_secure_erase(target: &str) -> Result<()> {
    use std::env;
    let pass = env::var("RUST_WIPE_WINDOWS_PASSTHROUGH").map(|v| v == "1").unwrap_or(false);
    let ack = env::var("RUST_WIPE_WINDOWS_ALLOW_DANGER").map(|v| v.eq_ignore_ascii_case("YES")).unwrap_or(false);
    let wl = env::var("RUST_WIPE_WINDOWS_TARGET_WHITELIST").unwrap_or_default();
    let allowed = wl.split(';').any(|s| s.eq_ignore_ascii_case(target));
    if !(pass && ack && allowed) {
        return Err(anyhow!("Windows pass-through secure erase is disabled. To enable, set RUST_WIPE_WINDOWS_PASSTHROUGH=1, RUST_WIPE_WINDOWS_ALLOW_DANGER=YES, and include the exact target in RUST_WIPE_WINDOWS_TARGET_WHITELIST (semicolon-separated)."));
    }

    if env::var("RUST_WIPE_WINDOWS_SIMULATE").map(|v| v == "1").unwrap_or(false) {
        warn!("Windows pass-through SIMULATE=1: performing file-based dry-run instead of IOCTL device command");
        let p = std::path::Path::new(target);
        if p.is_file() {
            let _ = wipe_file_zeroes(target, "nist-clear")?;
            return Ok(());
        } else {
            return Err(anyhow!("Simulation mode requires target to be a regular file path"));
        }
    }

    #[cfg(feature = "win_ioctl")]
    {
        // Scaffold: place-holder for IOCTL pass-through (ATA/NVMe sanitize / secure erase).
        // Intentionally not implemented to avoid accidental data loss. Implementors can add
        // DeviceIoControl calls with IOCTL_ATA_PASS_THROUGH / NVMe sanitize here.
        return Err(anyhow!("Windows IOCTL pass-through not implemented. This is a scaffold. Proceed to implement ATA/NVMe pass-through under 'win_ioctl' feature."));
    }
    #[cfg(not(feature = "win_ioctl"))]
    {
        return Err(anyhow!("Rebuild with --features win_ioctl to enable Windows IOCTL scaffold (still non-operational by default)."));
    }
}

fn hpa_dco_detect(target: &str) -> Result<()> {
    if cfg!(target_os = "linux") {
        let info = Command::new("/bin/sh").args(["-c", &format!("hdparm -I {}", shell_escape(target))]).output().with_context(|| "failed hdparm -I")?;
        let hpa = Command::new("/bin/sh").args(["-c", &format!("hdparm -N {}", shell_escape(target))]).output().with_context(|| "failed hdparm -N")?;
        let json = json!({
            "hdparm_I": String::from_utf8_lossy(&info.stdout),
            "hdparm_N": String::from_utf8_lossy(&hpa.stdout),
        });
        println!("{}", serde_json::to_string_pretty(&json)?);
        Ok(())
    } else {
        Err(anyhow!("HPA/DCO detect not implemented on this OS"))
    }
}

fn hpa_dco_remove(target: &str) -> Result<()> {
    if cfg!(target_os = "linux") {
        // Attempt to remove HPA (set max to native). Extremely dangerous. Requires supported drive.
        let cmd = format!("hdparm -N pMAX {} --yes-i-know-what-i-am-doing", shell_escape(target));
        let output = Command::new("/bin/sh").args(["-c", &cmd]).output().with_context(|| "failed hdparm -N pMAX")?;
        if !output.status.success() { return Err(anyhow!("hdparm HPA removal failed: {}", String::from_utf8_lossy(&output.stderr))); }
        // DCO restore if available
        let _ = Command::new("/bin/sh").args(["-c", &format!("hdparm --dco-restore {}", shell_escape(target))]).status();
        Ok(())
    } else {
        Err(anyhow!("HPA/DCO removal not implemented on this OS"))
    }
}

fn generate_pdf_via_api(api: &str, log_json: &serde_json::Value, output_path: &str) -> Result<()> {
    let url = format!("{}/certificate/pdf", api.trim_end_matches('/'));
    let client = reqwest::blocking::Client::new();
    let resp = client.post(url).json(log_json).send()?;
    if !resp.status().is_success() {
        return Err(anyhow!("API returned status {}", resp.status()));
    }
    let hash_hdr = resp
        .headers()
        .get("x-certificate-hash")
        .and_then(|v| v.to_str().ok())
        .map(|s| s.to_string());

    let bytes = resp.bytes()?;
    let mut file = File::create(output_path)?;
    file.write_all(&bytes)?;
    if let Some(h) = hash_hdr {
        info!("Certificate hash: {}", h);
    }
    Ok(())
}

#[derive(Debug, Deserialize, Serialize)]
struct DeviceCandidate {
    path: String,
    model: Option<String>,
    size: Option<u64>,
}

fn device_candidates() -> Result<Vec<DeviceCandidate>> {
    let mut out: Vec<DeviceCandidate> = Vec::new();
    if cfg!(target_os = "windows") {
        let ps = "Get-Disk | Select-Object Number,FriendlyName,SerialNumber,Size | ConvertTo-Json -Depth 4";
        let output = Command::new("powershell").args(["-NoProfile", "-Command", ps]).output()?;
        if output.status.success() {
            let stdout = String::from_utf8_lossy(&output.stdout);
            let v: serde_json::Value = serde_json::from_str(&stdout).unwrap_or(serde_json::Value::Null);
            let arr = if v.is_array() { v } else { serde_json::Value::Array(vec![v]) };
            if let Some(list) = arr.as_array() {
                for it in list {
                    let num = it.get("Number").and_then(|x| x.as_u64()).unwrap_or(0);
                    let path = format!("\\\\.\\PhysicalDrive{}", num);
                    let model = it.get("FriendlyName").and_then(|x| x.as_str()).map(|s| s.to_string());
                    let size = it.get("Size").and_then(|x| x.as_u64());
                    out.push(DeviceCandidate { path, model, size });
                }
            }
        }
    } else if cfg!(target_os = "linux") {
        let output = Command::new("/bin/sh").args(["-c", "lsblk -J -o NAME,TYPE,SIZE,MODEL,PATH,SERIAL"]).output()?;
        if output.status.success() {
            let stdout = String::from_utf8_lossy(&output.stdout);
            let v: serde_json::Value = serde_json::from_str(&stdout).unwrap_or(serde_json::Value::Null);
            if let Some(arr) = v.get("blockdevices").and_then(|x| x.as_array()) {
                for it in arr {
                    let typ = it.get("type").and_then(|x| x.as_str()).unwrap_or("");
                    if typ == "disk" {
                        let path = it.get("path").and_then(|x| x.as_str()).unwrap_or("").to_string();
                        let model = it.get("model").and_then(|x| x.as_str()).map(|s| s.to_string());
                        let size_str = it.get("size").and_then(|x| x.as_str());
                        let size = size_str.and_then(|s| s.replace(|c: char| !c.is_ascii_digit(), "").parse::<u64>().ok());
                        out.push(DeviceCandidate { path, model, size });
                    }
                }
            }
        }
    } else if cfg!(target_os = "macos") {
        let output = Command::new("/bin/sh").args(["-c", "diskutil list"]).output()?;
        if output.status.success() {
            let stdout = String::from_utf8_lossy(&output.stdout);
            for line in stdout.lines() {
                if line.trim_start().starts_with("/dev/disk") {
                    let disk = line.trim().split_whitespace().next().unwrap_or("");
                    let rdisk = disk.replacen("/dev/disk", "/dev/rdisk", 1);
                    out.push(DeviceCandidate { path: rdisk, model: None, size: None });
                }
            }
        }
    }
    Ok(out)
}

fn format_bytes(n: u64) -> String {
    const KB: u64 = 1024;
    const MB: u64 = KB * 1024;
    const GB: u64 = MB * 1024;
    const TB: u64 = GB * 1024;
    if n >= TB { format!("{:.2} TB", n as f64 / TB as f64) }
    else if n >= GB { format!("{:.2} GB", n as f64 / GB as f64) }
    else if n >= MB { format!("{:.2} MB", n as f64 / MB as f64) }
    else if n >= KB { format!("{:.2} KB", n as f64 / KB as f64) }
    else { format!("{} B", n) }
}

fn menu() -> Result<()> {
    println!("=== Secure Wipe Menu (prototype) ===");
    println!("This interface is intended for use in a bootable environment. Use with extreme care.\n");
    let cands = device_candidates()?;
    if cands.is_empty() {
        println!("No disk candidates found.");
        return Ok(())
    }
    for (i, c) in cands.iter().enumerate() {
        let sz = if let Some(s) = c.size { format_bytes(s) } else { "?".to_string() };
        let mdl = c.model.clone().unwrap_or_else(|| "?".to_string());
        println!("[{i}] {path}  {sz}  {mdl}", i=i, path=c.path, sz=sz, mdl=mdl);
    }
    println!("\nEnter index to wipe, or 'q' to quit:");
    let mut input = String::new();
    std::io::stdin().read_line(&mut input)?;
    let s = input.trim();
    if s.eq_ignore_ascii_case("q") { return Ok(()) }
    let idx: usize = s.parse().map_err(|_| anyhow!("invalid selection"))?;
    let target = cands.get(idx).ok_or_else(|| anyhow!("selection out of range"))?.path.clone();

    println!("\nChoose algorithm [nist-clear | dod-5220{}]:", if cfg!(target_os = "linux") { " | nist-purge" } else { "" });
    input.clear();
    std::io::stdin().read_line(&mut input)?;
    let algorithm = input.trim().to_string();
    if algorithm.is_empty() { return Err(anyhow!("no algorithm provided")) }

    println!("\nType EXACTLY: I UNDERSTAND");
    input.clear();
    std::io::stdin().read_line(&mut input)?;
    if input.trim() != "I UNDERSTAND" { return Err(anyhow!("confirmation failed")) }

    println!("\nType EXACT target to confirm: {}", target);
    input.clear();
    std::io::stdin().read_line(&mut input)?;
    if input.trim() != target { return Err(anyhow!("target confirmation failed")) }

    // Determine size automatically
    let size = get_device_size_bytes(&target)?;
    println!("Detected size: {}", format_bytes(size));

    // Execute
    if algorithm == "nist-purge" {
        if !cfg!(target_os = "linux") { return Err(anyhow!("nist-purge only supported on Linux")); }
        let log = purge_device(&target, size)?;
        let log_path = format!("{}.wipe.json", target.replace(['\\', '/', ':'], "_"));
        fs::write(&log_path, serde_json::to_vec_pretty(&log)?)?;
        println!("Completed purge. Log at {}", log_path);
    } else {
        let log = wipe_device_patterns(&target, &algorithm, size)?;
        let log_path = format!("{}.wipe.json", target.replace(['\\', '/', ':'], "_"));
        fs::write(&log_path, serde_json::to_vec_pretty(&log)?)?;
        println!("Completed wipe. Log at {}", log_path);
    }

    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Read as _;

    #[test]
    fn dry_run_wipe_overwrites_file_with_zeroes() {
        let dir = std::env::temp_dir();
        let path = dir.join(format!("rust_wipe_test_{}.bin", chrono::Utc::now().timestamp_nanos_opt().unwrap_or(0)));
        let path_str = path.to_string_lossy().to_string();

        // Create a small file with non-zero data
        {
            let mut f = File::create(&path).expect("create temp file");
            f.write_all(b"abcdefghijklmnopqrstuvwxyz").expect("write");
        }

        let log = wipe_file_zeroes(&path_str, "nist-clear").expect("wipe file");
        assert_eq!(log.bytes_written, 26);
        assert_eq!(log.status, "success");

        // Read back and ensure all bytes are zero
        let mut f = File::open(&path).expect("open temp file");
        let mut buf = Vec::new();
        f.read_to_end(&mut buf).expect("read temp file");
        assert!(buf.iter().all(|b| *b == 0));

        // Cleanup best-effort
        let _ = std::fs::remove_file(&path);
    }
}
