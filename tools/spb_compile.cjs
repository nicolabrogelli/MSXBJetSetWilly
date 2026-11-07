#!/usr/bin/env node
// Standalone SamPr Basic compiler runner using the VS Code extension compiler engine
const fs = require('fs');
const path = require('path');
const Module = require('module');

const origLoad = Module._load;
Module._load = function(request) {
  if (request === 'vscode') return {};
  return origLoad.apply(this, arguments);
};

const extensionsDir = path.join(process.env.USERPROFILE || 'C:/Users/nicol', '.vscode', 'extensions');
const samprDirs = fs.existsSync(extensionsDir) ? fs.readdirSync(extensionsDir).filter(f => f.startsWith('fpracek.samprbasic-')).sort() : [];
const samprDir = samprDirs.length > 0 ? path.join(extensionsDir, samprDirs[samprDirs.length - 1]) : path.join(extensionsDir, 'fpracek.samprbasic-1.7.2');
const extPath = path.join(samprDir, 'dist', 'extension.js');
const toolsDir = path.join(samprDir, 'tools');

let extSrc = fs.readFileSync(extPath, 'utf8');
extSrc += '\n; module.exports.compile = compile;\n';

const extModule = new Module('sampr-ext');
extModule._compile(extSrc, 'sampr-ext.js');

const targetFile = process.argv[2] || 'JSW000.SPB';
const projectDir = path.resolve(process.argv[3] || '.');

console.log(`Compiling ${targetFile} in ${projectDir}...`);
const res = extModule.exports.compile(projectDir, toolsDir, targetFile);

console.log(`Compilation result: ok=${res.ok}, kind=${res.kind}, output=${res.output}`);
if (res.diagnostics && res.diagnostics.length > 0) {
  console.log('Diagnostics:');
  for (const d of res.diagnostics) {
    console.log(`  [${d.file}:${d.line}] Error ${d.code}: ${d.message}`);
  }
}
if (!res.ok) {
  process.exit(1);
}

// Ensure ASCII8 auto-detection signature is present in the ROM for emulators (openMSX, Emulicious, WebMSX)
if (res.kind === 'rom' && res.output) {
  const romPath = path.join(projectDir, res.output);
  if (fs.existsSync(romPath)) {
    const buf = fs.readFileSync(romPath);
    // 8 writes to 0x6800 and 0x7800 (ld (0x6800), a : ld (0x7800), a) in segment 12 padding
    const sig = Buffer.from([
      0x32, 0x00, 0x68, 0x32, 0x00, 0x78,
      0x32, 0x00, 0x68, 0x32, 0x00, 0x78,
      0x32, 0x00, 0x68, 0x32, 0x00, 0x78,
      0x32, 0x00, 0x68, 0x32, 0x00, 0x78
    ]);
    const targetOffset = buf.length - 64;
    if (buf.length >= targetOffset + sig.length) {
      sig.copy(buf, targetOffset);
      fs.writeFileSync(romPath, buf);
      console.log('Injected ASCII8 emulator auto-detect signature into ROM padding.');
    }
  }
}
