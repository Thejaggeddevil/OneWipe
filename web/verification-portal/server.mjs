import express from 'express';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const root = path.resolve(__dirname);

app.use(express.static(root, { extensions: ['html'] }));

const port = process.env.PORT || 5173;
app.listen(port, () => {
  console.log(`verification-portal served on http://localhost:${port}`);
});