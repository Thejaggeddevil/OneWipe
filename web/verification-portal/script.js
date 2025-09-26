(() => {
  'use strict';
  
  const $ = (id) => document.getElementById(id);
  const $$ = (selector) => document.querySelectorAll(selector);
  
  // Utility functions
  const formatFileSize = (bytes) => {
    if (bytes === 0) return '0 Bytes';
    const k = 1024;
    const sizes = ['Bytes', 'KB', 'MB', 'GB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
  };
  
  const isValidSHA256 = (hash) => /^[a-fA-F0-9]{64}$/.test(hash);
  
  const showStatus = (element, text, type = 'ok') => {
    if (!element) return;
    element.textContent = text;
    element.className = `status ${type}`;
  };
  
  const showResult = (element, content, show = true) => {
    if (!element) return;
    element.textContent = content;
    element.style.display = show ? 'block' : 'none';
  };
  
  const setLoading = (button, isLoading) => {
    if (!button) return;
    button.disabled = isLoading;
    if (isLoading) {
      button.classList.add('loading');
      button.dataset.originalText = button.textContent;
      button.textContent = 'Processing...';
    } else {
      button.classList.remove('loading');
      if (button.dataset.originalText) {
        button.textContent = button.dataset.originalText;
        delete button.dataset.originalText;
      }
    }
  };
  
  // File handling
  const logFileInput = $('logFile');
  const fileInfo = $('fileInfo');
  
  if (logFileInput && fileInfo) {
    logFileInput.addEventListener('change', (e) => {
      const file = e.target.files?.[0];
      if (file) {
        const size = formatFileSize(file.size);
        const modified = new Date(file.lastModified).toLocaleString();
        fileInfo.innerHTML = `
          <div style="color: var(--accent);">✓ Selected: ${file.name}</div>
          <div>Size: ${size} | Modified: ${modified}</div>
        `;
      } else {
        fileInfo.innerHTML = '';
      }
    });
  }
  
  // Certificate generation
  const genBtn = $('btnGenerate');
  const genStatus = $('genStatus');
  const genInfo = $('genInfo');
  
  if (genBtn) {
    genBtn.addEventListener('click', async () => {
      const file = $('logFile')?.files?.[0];
      const apiBase = $('apiBase')?.value || 'http://localhost:4000';
      
      // Reset UI
      showStatus(genStatus, '', 'ok');
      showResult(genInfo, '', false);
      
      // Validation
      if (!file) {
        showStatus(genStatus, '⚠️ Please select a JSON log file first', 'warn');
        return;
      }
      
      if (file.type !== 'application/json' && !file.name.endsWith('.json')) {
        showStatus(genStatus, '⚠️ Please select a valid JSON file', 'warn');
        return;
      }
      
      if (file.size > 10 * 1024 * 1024) { // 10MB limit
        showStatus(genStatus, '⚠️ File size too large (max 10MB)', 'warn');
        return;
      }
      
      setLoading(genBtn, true);
      showStatus(genStatus, '🔄 Reading file...', 'warn');
      
      try {
        const text = await file.text();
        let json;
        
        try {
          json = JSON.parse(text);
        } catch (parseError) {
          throw new Error(`Invalid JSON format: ${parseError.message}`);
        }
        
        showStatus(genStatus, '🔄 Generating certificate...', 'warn');
        
        const controller = new AbortController();
        const timeoutId = setTimeout(() => controller.abort(), 30000); // 30s timeout
        
        const res = await fetch(`${apiBase.replace(/\/$/, '')}/certificate/pdf`, {
          method: 'POST',
          headers: { 
            'Content-Type': 'application/json',
            'User-Agent': 'Verification-Portal/1.0'
          },
          body: JSON.stringify(json),
          signal: controller.signal
        });
        
        clearTimeout(timeoutId);
        
        if (!res.ok) {
          const errorText = await res.text();
          let errorMessage = `API error ${res.status}`;
          try {
            const errorJson = JSON.parse(errorText);
            errorMessage += `: ${errorJson.error || errorJson.message || 'Unknown error'}`;
          } catch {
            errorMessage += `: ${errorText || 'Unknown error'}`;
          }
          throw new Error(errorMessage);
        }
        
        const hash = res.headers.get('X-Certificate-Hash');
        const sig = res.headers.get('X-Certificate-Signature');
        const blob = await res.blob();
        
        if (blob.size === 0) {
          throw new Error('Received empty PDF response');
        }
        
        // Create download link and auto-download
        const url = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = url;
        a.download = `certificate-${hash?.substring(0, 8) || Date.now()}.pdf`;
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        
        // Also open in new tab
        window.open(url, '_blank');
        
        // Clean up URL after a delay
        setTimeout(() => URL.revokeObjectURL(url), 10000);
        
        showStatus(genStatus, '✅ Certificate Generated', 'ok');
        
        const resultText = [
          `🆔 Certificate Hash: ${hash || '(missing from response)'}`,
          `📝 File: ${file.name} (${formatFileSize(file.size)})`,
          `🔐 Digital Signature: ${sig ? 'Present' : 'Not configured'}`,
          `📄 PDF Size: ${formatFileSize(blob.size)}`,
          `⏰ Generated: ${new Date().toLocaleString()}`,
          '',
          '📋 Actions:',
          '• PDF has been downloaded automatically',
          '• PDF opened in new tab for viewing',
          '• Certificate hash recorded on blockchain',
          '',
          hash ? `💾 Save this hash for verification: ${hash}` : '⚠️ No certificate hash received'
        ].join('\n');
        
        showResult(genInfo, resultText, true);
        
        // Auto-populate verify field if hash is available
        if (hash && $('hash')) {
          $('hash').value = hash;
        }
        
      } catch (e) {
        let errorMessage = 'Unknown error occurred';
        
        if (e.name === 'AbortError') {
          errorMessage = 'Request timed out after 30 seconds';
        } else if (e.message.includes('Failed to fetch')) {
          errorMessage = 'Cannot connect to API. Please check the API endpoint and your connection.';
        } else {
          errorMessage = e.message || e.toString();
        }
        
        showStatus(genStatus, '❌ Generation Failed', 'err');
        showResult(genInfo, `Error Details:\n${errorMessage}\n\nTroubleshooting:\n• Check if the API server is running\n• Verify the API endpoint URL\n• Ensure the JSON file is valid\n• Check your internet connection`, true);
      } finally {
        setLoading(genBtn, false);
      }
    });
  }
  
  // Certificate verification
  const verBtn = $('btnVerify');
  const verStatus = $('verStatus');
  const verInfo = $('verInfo');
  const clearBtn = $('btnClear');
  
  if (verBtn) {
    verBtn.addEventListener('click', async () => {
      const hash = $('hash')?.value?.trim();
      const apiBase = $('apiBase2')?.value || 'http://localhost:4000';
      
      // Reset UI
      showStatus(verStatus, '', 'ok');
      showResult(verInfo, '', false);
      
      // Validation
      if (!hash) {
        showStatus(verStatus, '⚠️ Please enter a certificate hash', 'warn');
        return;
      }
      
      if (!isValidSHA256(hash)) {
        showStatus(verStatus, '⚠️ Invalid hash format (must be 64 hex characters)', 'warn');
        return;
      }
      
      setLoading(verBtn, true);
      showStatus(verStatus, '🔄 Verifying...', 'warn');
      
      try {
        const controller = new AbortController();
        const timeoutId = setTimeout(() => controller.abort(), 15000); // 15s timeout
        
        const res = await fetch(`${apiBase.replace(/\/$/, '')}/verify`, {
          method: 'POST',
          headers: { 
            'Content-Type': 'application/json',
            'User-Agent': 'Verification-Portal/1.0'
          },
          body: JSON.stringify({ certificateHash: hash }),
          signal: controller.signal
        });
        
        clearTimeout(timeoutId);
        
        if (!res.ok) {
          const errorText = await res.text();
          let errorMessage = `API error ${res.status}`;
          try {
            const errorJson = JSON.parse(errorText);
            errorMessage += `: ${errorJson.error || errorJson.message || 'Unknown error'}`;
          } catch {
            errorMessage += `: ${errorText || 'Unknown error'}`;
          }
          throw new Error(errorMessage);
        }
        
        const data = await res.json();
        
        const isVerified = data.verified === true;
        const statusIcon = isVerified ? '✅' : '❌';
        const statusText = isVerified ? 'Verified' : 'Not Verified';
        const statusType = isVerified ? 'ok' : 'err';
        
        showStatus(verStatus, `${statusIcon} ${statusText}`, statusType);
        
        // Format detailed results
        const resultLines = [
          `🔍 Verification Results`,
          `📋 Hash: ${data.certificateHash || hash}`,
          `${isVerified ? '✅' : '❌'} Status: ${statusText}`,
          '',
          '📊 Verification Sources:',
          `• Local Database: ${data.inStore ? '✅ Found' : '❌ Not found'}`,
          `• Blockchain: ${data.inChain ? '✅ Found' : '❌ Not found'}`,
          `• Source: ${data.source || 'Unknown'}`,
          '',
          `⏰ Verified: ${new Date().toLocaleString()}`,
          '',
          isVerified 
            ? '🎉 This certificate is authentic and has been verified against our records and blockchain.'
            : '⚠️ This certificate could not be verified. It may be invalid, tampered with, or not issued by our system.',
          '',
          '🔄 Raw API Response:',
          JSON.stringify(data, null, 2)
        ];
        
        showResult(verInfo, resultLines.join('\n'), true);
        
      } catch (e) {
        let errorMessage = 'Unknown error occurred';
        
        if (e.name === 'AbortError') {
          errorMessage = 'Verification timed out after 15 seconds';
        } else if (e.message.includes('Failed to fetch')) {
          errorMessage = 'Cannot connect to API. Please check the API endpoint and your connection.';
        } else {
          errorMessage = e.message || e.toString();
        }
        
        showStatus(verStatus, '❌ Verification Failed', 'err');
        showResult(verInfo, `Error Details:\n${errorMessage}\n\nTroubleshooting:\n• Check if the API server is running\n• Verify the API endpoint URL\n• Ensure the hash format is correct\n• Check your internet connection`, true);
      } finally {
        setLoading(verBtn, false);
      }
    });
  }
  
  // Clear button functionality
  if (clearBtn) {
    clearBtn.addEventListener('click', () => {
      const hashInput = $('hash');
      if (hashInput) {
        hashInput.value = '';
        hashInput.focus();
      }
      showStatus(verStatus, '', 'ok');
      showResult(verInfo, '', false);
    });
  }
  
  // Hash input validation
  const hashInput = $('hash');
  if (hashInput) {
    hashInput.addEventListener('input', (e) => {
      const value = e.target.value.trim();
      const isValid = isValidSHA256(value);
      
      if (value && !isValid) {
        e.target.style.borderColor = 'var(--err)';
        e.target.style.boxShadow = '0 0 0 3px rgba(248, 81, 73, 0.1)';
      } else {
        e.target.style.borderColor = '';
        e.target.style.boxShadow = '';
      }
    });
    
    // Allow paste and auto-verify
    hashInput.addEventListener('paste', (e) => {
      setTimeout(() => {
        const value = e.target.value.trim();
        if (isValidSHA256(value)) {
          // Auto-verify after paste if hash is valid
          setTimeout(() => {
            if (verBtn) verBtn.click();
          }, 500);
        }
      }, 100);
    });
  }
  
  // Keyboard shortcuts
  document.addEventListener('keydown', (e) => {
    // Ctrl+Enter or Cmd+Enter to generate certificate
    if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
      const activeElement = document.activeElement;
      if (activeElement?.id === 'logFile' || activeElement?.id === 'apiBase') {
        e.preventDefault();
        if (genBtn) genBtn.click();
      } else if (activeElement?.id === 'hash' || activeElement?.id === 'apiBase2') {
        e.preventDefault();
        if (verBtn) verBtn.click();
      }
    }
    
    // Escape to clear
    if (e.key === 'Escape') {
      if (clearBtn) clearBtn.click();
    }
  });
  
  // Copy hash functionality
  document.addEventListener('click', async (e) => {
    if (e.target.matches('[data-copy-hash]')) {
      const hash = e.target.dataset.copyHash;
      try {
        await navigator.clipboard.writeText(hash);
        const originalText = e.target.textContent;
        e.target.textContent = 'Copied!';
        setTimeout(() => {
          e.target.textContent = originalText;
        }, 2000);
      } catch (err) {
        console.warn('Failed to copy to clipboard:', err);
      }
    }
  });
  
  // Initialize app state
  console.log('🛡️ Secure Data Wiping Verification Portal initialized');
  console.log('📋 Features: Certificate generation, verification, blockchain integration');
  console.log('⌨️ Shortcuts: Ctrl+Enter (generate/verify), Escape (clear)');
})();
