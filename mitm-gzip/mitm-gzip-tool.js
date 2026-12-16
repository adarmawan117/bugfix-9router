"use strict";

const fs = require("fs");
const os = require("os");
const path = require("path");
const { execFileSync } = require("child_process");

const MARKER_COMMENT = "/* 9ROUTER_MITM_GZIP_PATCH */";
const LEGACY_MARKER = "function _dc(";

function getRuntimeServerPath() {
  const dataDir = process.env.DATA_DIR
    ? process.env.DATA_DIR
    : path.join(process.env.APPDATA || path.join(os.homedir(), "AppData", "Roaming"), "9router");
  return path.join(dataDir, "runtime", "mitm", "server.js");
}

function isPatched(src) {
  return src.includes(MARKER_COMMENT) || src.includes(LEGACY_MARKER);
}

function pickUniqueIdent(src, preferred) {
  let name = preferred;
  let n = 0;
  while (new RegExp(`\\b${name}\\b`).test(src)) {
    n += 1;
    name = `${preferred}${n}`;
  }
  return name;
}

function stripPatch(src) {
  let out = src;

  const markedStart = out.indexOf(MARKER_COMMENT);
  if (markedStart !== -1) {
    const markedEnd = out.indexOf("/* 9ROUTER_MITM_GZIP_PATCH_END */");
    if (markedEnd !== -1) {
      out = out.slice(0, markedStart) + out.slice(markedEnd + "/* 9ROUTER_MITM_GZIP_PATCH_END */".length);
    }
  }

  out = out.replace(
    'var _z=require("zlib");function _dc(e,t){if(!t||!t.length)return t;let a=String(e?.["content-encoding"]||"").toLowerCase();if(!a)return t;try{if(a.includes("gzip"))return _z.gunzipSync(t);if(a.includes("br"))return _z.brotliDecompressSync(t);if(a.includes("deflate"))return _z.inflateSync(t)}catch{}return t}',
    ""
  );
  out = out.replace(
    'new Set(["host","content-length","connection","transfer-encoding","content-type","authorization","content-encoding"])',
    'new Set(["host","content-length","connection","transfer-encoding","content-type","authorization"])'
  );
  out = out.replace(
    /let ([A-Za-z0-9_$]+)=([A-Za-z0-9_$]+)\(([A-Za-z0-9_$]+)\.headers,([A-Za-z0-9_$]+)\);if\((\1|[A-Za-z0-9_$]+)==="cursor"\)return ([A-Za-z0-9_$]+)\[([A-Za-z0-9_$]+)\]\.intercept\(\3,([A-Za-z0-9_$]+),\1,null,([A-Za-z0-9_$]+)\);let ([A-Za-z0-9_$]+)=([A-Za-z0-9_$]+)\(\3\.url,\1\);if\(\10&&\(([A-Za-z0-9_$]+)\[\7\]\|\|\[\]\)\.some\(([A-Za-z0-9_$]+)=>\13\.test\(\10\)\)\)return \9\(\3,\8,\4\);let ([A-Za-z0-9_$]+)=([A-Za-z0-9_$]+)\(\7,\10\);return \14\?\6\[\7\]\.intercept\(\3,\8,\1,\14,\9\):\9\(\3,\8,\4\)/,
    (_m, _u, _dcFn, req, body, cursorTool, handlers, tool, res, pass, model, extract, noMap, iter, alias, resolveAlias) =>
      `if(${tool}==="cursor")return ${handlers}[${tool}].intercept(${req},${res},${body},null,${pass});let ${model}=${extract}(${req}.url,${body});if(${model}&&(${noMap}[${tool}]||[]).some(${iter}=>${iter}.test(${model})))return ${pass}(${req},${res},${body});let ${alias}=${resolveAlias}(${tool},${model});return ${alias}?${handlers}[${tool}].intercept(${req},${res},${body},${alias},${pass}):${pass}(${req},${res},${body})`
  );

  return out;
}

function applyPatchToSource(src) {
  const headerSetRegex = /(new Set\(\["host","content-length","connection","transfer-encoding","content-type","authorization")(\]\))/;
  if (!headerSetRegex.test(src)) {
    throw new Error("Target header filter Set in fetchRouter was not found.");
  }

  const readBodyRegex = /(function ([A-Za-z0-9_$]+)\(([A-Za-z0-9_$]+)\)\{return new Promise\(\(([A-Za-z0-9_$]+),([A-Za-z0-9_$]+)\)=>\{let ([A-Za-z0-9_$]+)=\[\];\3\.on\("data",([A-Za-z0-9_$]+)=>\6\.push\(\7\)\),\3\.on\("end",\(\)=>\4\(Buffer\.concat\(\6\)\)\),\3\.on\("error",\5\)\}\)\})/;
  const readBodyMatch = src.match(readBodyRegex);
  if (!readBodyMatch) {
    throw new Error("Target request body reader function in MITM server.js was not found.");
  }

  const readBodyFnName = readBodyMatch[2];
  const handlerRegex = new RegExp(
    `(let ([A-Za-z0-9_$]+)=await ${readBodyFnName}\\(([A-Za-z0-9_$]+)\\);` +
      `if\\(([A-Za-z0-9_$]+)&&([A-Za-z0-9_$]+)\\(\\3,\\2,"raw"\\),\\3\\.headers\\[([A-Za-z0-9_$]+)\\.name\\]===\\6\\.value\\)return ([A-Za-z0-9_$]+)\\(\\3,([A-Za-z0-9_$]+),\\2\\);` +
      `let ([A-Za-z0-9_$]+)=([A-Za-z0-9_$]+)\\(\\3\\.headers\\.host\\);` +
      `if\\(!\\9\\|\\|!([A-Za-z0-9_$]+)\\(\\9,\\3\\)\\)return \\7\\(\\3,\\8,\\2\\);)` +
      `if\\(\\9==="cursor"\\)return ([A-Za-z0-9_$]+)\\[\\9\\]\\.intercept\\(\\3,\\8,\\2,null,\\7\\);` +
      `let ([A-Za-z0-9_$]+)=([A-Za-z0-9_$]+)\\(\\3\\.url,\\2\\);` +
      `if\\(\\13&&\\(([A-Za-z0-9_$]+)\\[\\9\\]\\|\\|\\[\\]\\)\\.some\\(([A-Za-z0-9_$]+)=>\\16\\.test\\(\\13\\)\\)\\)return \\7\\(\\3,\\8,\\2\\);` +
      `let ([A-Za-z0-9_$]+)=([A-Za-z0-9_$]+)\\(\\9,\\13\\);` +
      `return \\17\\?\\12\\[\\9\\]\\.intercept\\(\\3,\\8,\\2,\\17,\\7\\):\\7\\(\\3,\\8,\\2\\)`
  );

  const handlerMatch = src.match(handlerRegex);
  if (!handlerMatch) {
    throw new Error("Target MITM request dispatch block in server.js was not found.");
  }

  const zlibIdent = pickUniqueIdent(src, "_9rZlib");
  const dcIdent = pickUniqueIdent(src, "_9rDecompress");
  const plainIdent = pickUniqueIdent(src, "_9rPlain");

  const helperBlock =
    `${MARKER_COMMENT}var ${zlibIdent}=require("zlib");` +
    `function ${dcIdent}(e,t){if(!t||!t.length)return t;let a=String(e?.["content-encoding"]||"").toLowerCase();` +
    `if(!a)return t;try{if(a.includes("gzip"))return ${zlibIdent}.gunzipSync(t);` +
    `if(a.includes("br"))return ${zlibIdent}.brotliDecompressSync(t);` +
    `if(a.includes("deflate"))return ${zlibIdent}.inflateSync(t)}catch{}return t}/* 9ROUTER_MITM_GZIP_PATCH_END */`;

  let patched = src.replace(headerSetRegex, '$1,"content-encoding"$2');
  patched = patched.replace(readBodyRegex, `${helperBlock}$1`);
  patched = patched.replace(handlerRegex, (
    _full,
    prefix,
    body,
    req,
    _isDev,
    _dump,
    _hdr,
    pass,
    res,
    tool,
    _getTool,
    _isChat,
    handlers,
    model,
    extract,
    noMap,
    iter,
    alias,
    resolveAlias
  ) => (
    `${prefix}` +
    `let ${plainIdent}=${dcIdent}(${req}.headers,${body});` +
    `if(${tool}==="cursor")return ${handlers}[${tool}].intercept(${req},${res},${plainIdent},null,${pass});` +
    `let ${model}=${extract}(${req}.url,${plainIdent});` +
    `if(${model}&&(${noMap}[${tool}]||[]).some(${iter}=>${iter}.test(${model})))return ${pass}(${req},${res},${body});` +
    `let ${alias}=${resolveAlias}(${tool},${model});` +
    `return ${alias}?${handlers}[${tool}].intercept(${req},${res},${plainIdent},${alias},${pass}):${pass}(${req},${res},${body})`
  ));

  return patched;
}

function syncRuntimeCopy(pkgPath, runtimePath) {
  const runtimeDir = path.dirname(runtimePath);
  if (!fs.existsSync(path.dirname(runtimeDir))) {
    return false;
  }
  fs.mkdirSync(runtimeDir, { recursive: true });
  fs.copyFileSync(pkgPath, runtimePath);
  return true;
}

function verifyJsSyntax(filePath) {
  execFileSync(process.execPath, ["--check", filePath], { stdio: "pipe" });
}

function runPatch(pkgPath, runtimePath) {
  if (!fs.existsSync(pkgPath)) {
    throw new Error(`Target file not found: ${pkgPath}`);
  }
  const bakPath = `${pkgPath}.bak`;
  const current = fs.readFileSync(pkgPath, "utf8");

  if (isPatched(current)) {
    console.log("[INFO] Patch MITM gzip sudah terpasang pada server.js.");
    verifyJsSyntax(pkgPath);
    if (syncRuntimeCopy(pkgPath, runtimePath)) {
      console.log(`[OK] Salinan runtime disinkronkan: ${runtimePath}`);
    }
    return;
  }

  fs.copyFileSync(pkgPath, bakPath);
  console.log(`[OK] Backup asli disimpan di: ${bakPath}`);

  const patched = applyPatchToSource(current);
  fs.writeFileSync(pkgPath, patched, "utf8");

  try {
    verifyJsSyntax(pkgPath);
  } catch (err) {
    fs.copyFileSync(bakPath, pkgPath);
    throw new Error(`Verifikasi sintaks gagal, backup dipulihkan: ${err.message}`);
  }

  console.log("[OK] Patch dekompresi gzip/br/deflate berhasil diterapkan.");
  if (syncRuntimeCopy(pkgPath, runtimePath)) {
    verifyJsSyntax(runtimePath);
    console.log(`[OK] Salinan runtime diperbarui: ${runtimePath}`);
  }
}

function runRollback(pkgPath, runtimePath) {
  if (!fs.existsSync(pkgPath)) {
    throw new Error(`Target file not found: ${pkgPath}`);
  }
  const bakPath = `${pkgPath}.bak`;
  const current = fs.readFileSync(pkgPath, "utf8");

  if (fs.existsSync(bakPath)) {
    const bakContent = fs.readFileSync(bakPath, "utf8");
    if (!isPatched(bakContent)) {
      fs.copyFileSync(bakPath, pkgPath);
      verifyJsSyntax(pkgPath);
      console.log(`[OK] File dipulihkan dari backup asli: ${bakPath}`);
      if (syncRuntimeCopy(pkgPath, runtimePath)) {
        verifyJsSyntax(runtimePath);
        console.log(`[OK] Salinan runtime ikut dipulihkan: ${runtimePath}`);
      }
      return;
    }
  }

  if (!isPatched(current)) {
    console.log("[INFO] server.js sudah dalam kondisi asli.");
    return;
  }

  const restored = stripPatch(current);
  if (isPatched(restored)) {
    throw new Error("Rollback otomatis tidak dapat menghapus patch sepenuhnya.");
  }
  fs.writeFileSync(pkgPath, restored, "utf8");
  verifyJsSyntax(pkgPath);
  console.log("[OK] Patch berhasil dihapus secara langsung dari server.js.");

  if (syncRuntimeCopy(pkgPath, runtimePath)) {
    verifyJsSyntax(runtimePath);
    console.log(`[OK] Salinan runtime ikut diperbarui: ${runtimePath}`);
  }
}

function main() {
  const [command, pkgPathArg, runtimePathArg] = process.argv.slice(2);
  if (!command || !pkgPathArg) {
    console.error("Usage: node mitm-gzip-tool.js <patch|rollback> <path-to-mitm-server.js> [runtime-server.js]");
    process.exit(1);
  }
  const runtimePath = runtimePathArg || getRuntimeServerPath();

  if (command === "patch") {
    runPatch(pkgPathArg, runtimePath);
  } else if (command === "rollback") {
    runRollback(pkgPathArg, runtimePath);
  } else {
    console.error(`Unknown command: ${command}`);
    process.exit(1);
  }
}

if (require.main === module) {
  try {
    main();
  } catch (err) {
    console.error(`[ERROR] ${err.message}`);
    process.exit(2);
  }
}

module.exports = { applyPatchToSource, stripPatch, isPatched };
