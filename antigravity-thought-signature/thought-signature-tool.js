"use strict";

const fs = require("fs");
const path = require("path");
const { execFileSync } = require("child_process");

const Z_START = "/* 9ROUTER_THOUGHT_SIG_Z_PATCH */";
const Z_END = "/* 9ROUTER_THOUGHT_SIG_Z_PATCH_END */";
const EXEC_START = "/* 9ROUTER_THOUGHT_SIG_EXEC_PATCH */";
const EXEC_END = "/* 9ROUTER_THOUGHT_SIG_EXEC_PATCH_END */";

const IDENT = "[A-Za-z0-9_$]+";

const Z_HEADER_RE = new RegExp(`c\\.d\\(${IDENT},\\{[^}]*\\bhi:\\(\\)\\=>(${IDENT})[^}]*\\}`, "g");

const Z_ORIG_RE = new RegExp(
  `function (${IDENT})\\((${IDENT}),(${IDENT})\\)\\{` +
    `if\\(!\\3\\.gemini\\|\\|!\\3\\.policy\\.enabled\\|\\|!\\3\\.policy\\.importedToolFallback\\)return;` +
    `let (${IDENT})=\\3\\.policy\\.importedToolFallback\\(\\3\\.model\\),(${IDENT})=\\(\\2\\.request\\?\\?\\2\\)\\.contents;` +
    `if\\(\\4&&Array\\.isArray\\(\\5\\)\\)for\\(let\\[(${IDENT}),(${IDENT})\\]of \\5\\.entries\\(\\)\\)\\{` +
    `if\\(\\7\\?\\.role!==(${IDENT})\\.RV\\.MODEL\\|\\|!Array\\.isArray\\(\\7\\.parts\\)\\)continue;` +
    `let (${IDENT})=\\5\\[\\6\\+1\\];` +
    `if\\(\\9\\?\\.role!==\\8\\.RV\\.USER\\|\\|!Array\\.isArray\\(\\9\\.parts\\)\\)continue;` +
    `let (${IDENT})=\\7\\.parts\\.findIndex\\((${IDENT})=>\\11\\?\\.functionCall\\);` +
    `if\\(\\10<0\\|\\|(${identOrAny(IDENT)})\\(\\7\\.parts\\[\\10\\]\\)\\)continue;` +
    `let (${IDENT})=\\7\\.parts\\[\\10\\]\\.functionCall,(${IDENT})=\\9\\.parts\\.find\\((${IDENT})=>\\15\\?\\.functionResponse\\)\\?\\.functionResponse;` +
    `if\\(!\\13\\.name\\|\\|\\14\\?\\.name!==\\13\\.name\\|\\|\\14\\.id&&\\13\\.id&&\\14\\.id!==\\13\\.id\\)continue;` +
    `let (${IDENT})=\\[\\.\\.\\.\\7\\.parts\\];\\16\\[\\10\\]=\\{\\.\\.\\.\\16\\[\\10\\],\\[(${IDENT})\\]:\\4\\},\\5\\[\\6\\]=\\{\\.\\.\\.\\7,parts:\\16\\}\\}\\}`
);

function identOrAny(s) {
  return s;
}

const EXEC_ORIG_RE = new RegExp(
  `(${IDENT})=\\((${IDENT})\\.request\\?\\.contents\\|\\|\\[\\]\\)\\.map\\(` +
    `(${IDENT})=>\\{let (${IDENT})=\\3\\.role;\\3\\.parts\\?\\.some\\(${IDENT}=>${identOrAny(IDENT)}\\.functionResponse\\)&&\\(\\4="user"\\);` +
    `let (${IDENT})=\\3\\.parts\\?\\.filter\\(${IDENT}=>!${identOrAny(IDENT)}\\.thought\\|\\|${identOrAny(IDENT)}\\.functionCall\\|\\|${identOrAny(IDENT)}\\.thoughtSignature\\|\\|${identOrAny(IDENT)}\\.thought_signature\\);` +
    `return\\{\\.\\.\\.\\3,role:\\4,parts:\\5\\|\\|\\[\\]\\}\\}\\),(${IDENT})=\\(0,(${IDENT})\\.\\$J\\)\\(\\1,(${IDENT})\\)` +
    `(?=,${IDENT}=\\/claude\\/i\\.test\\(\\2\\.model\\|\\|\\8\\))`
);

const EXEC_PATCHED_RE = new RegExp(
  escapeRe(EXEC_START) +
    `\\(\\((${IDENT}),${IDENT},${IDENT},(${IDENT})\\)=>\\{[\\s\\S]*?return\\(0,(${IDENT})\\.\\$J\\)\\(\\1,\\2\\)\\}\\)\\((${IDENT}),[^,]+,[^,]+,${IDENT}\\)` +
    escapeRe(EXEC_END)
);

function escapeRe(str) {
  return str.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

function buildPatchedZ({ fnName, argReq, argCtx, roleEnum, sigLookup, sigProp, isRealSig }) {
  return (
    `${Z_START}` +
    `function ${fnName}(${argReq},${argCtx}){` +
    `if(!${argCtx}.gemini||!${argCtx}.policy.enabled||!${argCtx}.policy.importedToolFallback)return;` +
    `let _9rFb=${argCtx}.policy.importedToolFallback(${argCtx}.model),_9rContents=(${argReq}.request??${argReq}).contents;` +
    `if(!_9rFb||!Array.isArray(_9rContents))return;` +
    `for(let _9rI=0;_9rI<_9rContents.length;_9rI++){` +
    `let _9rM=_9rContents[_9rI];` +
    `if(_9rM?.role!==${roleEnum}.RV.MODEL||!Array.isArray(_9rM.parts))continue;` +
    `let _9rFcs=_9rM.parts.map(_9rP=>_9rP?.functionCall).filter(Boolean);` +
    `if(!_9rFcs.length)continue;` +
    `let _9rK=_9rI+1;` +
    `while(_9rK<_9rContents.length&&_9rContents[_9rK]?.role===${roleEnum}.RV.MODEL)_9rK++;` +
    `let _9rTrail=_9rK>=_9rContents.length,_9rResps=[];` +
    `for(let _9rJ=_9rK;_9rJ<_9rContents.length;_9rJ++){` +
    `let _9rT=_9rContents[_9rJ],_9rR=_9rT?.role;` +
    `if(!Array.isArray(_9rT?.parts))break;` +
    `let _9rHasFr=_9rT.parts.some(_9rP=>_9rP?.functionResponse);` +
    `if(_9rR!==${roleEnum}.RV.USER&&_9rR!=="function"&&_9rR!=="tool"&&!_9rHasFr)break;` +
    `if(_9rR===${roleEnum}.RV.MODEL)break;` +
    `for(let _9rP of _9rT.parts)_9rP?.functionResponse&&_9rResps.push(_9rP.functionResponse)` +
    `}` +
    `if(!_9rTrail&&!_9rFcs.some(_9rFc=>_9rFc.name&&_9rResps.some(_9rFr=>_9rFr?.name===_9rFc.name&&(!_9rFr.id||!_9rFc.id||_9rFr.id===_9rFc.id))))continue;` +
    `let _9rGrp=!1,_9rDirty=!1,_9rParts=_9rM.parts.map(_9rP=>{` +
    `if(!_9rP?.functionCall){_9rGrp=!1;return _9rP}` +
    `let _9rCur=${sigLookup}(_9rP);` +
    `if(_9rCur){_9rGrp=${isRealSig}(_9rCur)&&_9rCur!==_9rFb&&_9rCur!=="skip_thought_signature_validator"&&_9rCur!=="context_engineering_is_the_way_to_go";return _9rP}` +
    `if(_9rGrp)return _9rP;` +
    `return _9rDirty=!0,{..._9rP,[${sigProp}]:_9rFb}` +
    `});` +
    `_9rDirty&&(_9rContents[_9rI]={..._9rM,parts:_9rParts})` +
    `}` +
    `}` +
    `${Z_END}`
  );
}

function buildPatchedExec({ oVar, reqBodyVar, modelArg, modVar }) {
  return (
    `${EXEC_START}` +
    `((_9rContents,_9rModel,_9rCfg,_9rOrigModel)=>{` +
    `let _9rFb=_9rCfg?.thinkingReplay?.importedToolFallback?.(_9rModel);` +
    `if(_9rFb&&Array.isArray(_9rContents)){` +
    `for(let _9rI=0;_9rI<_9rContents.length;_9rI++){` +
    `let _9rM=_9rContents[_9rI];` +
    `if(_9rM?.role!=="model"||!Array.isArray(_9rM.parts))continue;` +
    `let _9rFcs=_9rM.parts.map(_9rP=>_9rP?.functionCall).filter(Boolean);` +
    `if(!_9rFcs.length)continue;` +
    `let _9rK=_9rI+1;` +
    `while(_9rK<_9rContents.length&&_9rContents[_9rK]?.role==="model")_9rK++;` +
    `let _9rTrail=_9rK>=_9rContents.length,_9rResps=[];` +
    `for(let _9rJ=_9rK;_9rJ<_9rContents.length&&_9rContents[_9rJ]?.role==="user"&&Array.isArray(_9rContents[_9rJ].parts);_9rJ++){` +
    `for(let _9rP of _9rContents[_9rJ].parts)_9rP?.functionResponse&&_9rResps.push(_9rP.functionResponse)` +
    `}` +
    `if(!_9rTrail&&!_9rFcs.some(_9rFc=>_9rFc.name&&_9rResps.some(_9rFr=>_9rFr?.name===_9rFc.name&&(!_9rFr.id||!_9rFc.id||_9rFr.id===_9rFc.id))))continue;` +
    `let _9rGrp=!1,_9rDirty=!1,_9rParts=_9rM.parts.map(_9rP=>{` +
    `if(!_9rP?.functionCall){_9rGrp=!1;return _9rP}` +
    `let _9rCur=_9rP.thoughtSignature??_9rP.thought_signature;` +
    `if("string"==typeof _9rCur&&_9rCur.trim()){_9rGrp=_9rCur!==_9rFb&&_9rCur!=="skip_thought_signature_validator"&&_9rCur!=="context_engineering_is_the_way_to_go";return _9rP}` +
    `if(_9rGrp)return _9rP;` +
    `return _9rDirty=!0,{..._9rP,thoughtSignature:_9rFb}` +
    `});` +
    `_9rDirty&&(_9rContents[_9rI]={..._9rM,parts:_9rParts})` +
    `}` +
    `}` +
    `return(0,${modVar}.$J)(_9rContents,_9rOrigModel)` +
    `})(${oVar},${reqBodyVar}.model||${modelArg},this.config,${modelArg})` +
    `${EXEC_END}`
  );
}

function patchSource(src) {
  let out = src;
  let appliedZ = false;
  let appliedExec = false;

  if (!out.includes(Z_START)) {
    const zMatch = out.match(Z_ORIG_RE);
    if (zMatch) {
      const hSlice = out.slice(Math.max(0, zMatch.index - 25000), zMatch.index);
      const hMatches = [...hSlice.matchAll(Z_HEADER_RE)];
      const hMatch = hMatches.at(-1);
      if (!hMatch) {
        throw new Error("Could not resolve real-signature validator identifier in thinking module.");
      }
      const patchedZ = buildPatchedZ({
        fnName: zMatch[1],
        argReq: zMatch[2],
        argCtx: zMatch[3],
        roleEnum: zMatch[8],
        sigLookup: zMatch[12],
        sigProp: zMatch[17],
        isRealSig: hMatch[1],
      });
      out = out.replace(Z_ORIG_RE, patchedZ);
      appliedZ = true;
    }
  }

  if (!out.includes(EXEC_START)) {
    const eMatch = out.match(EXEC_ORIG_RE);
    if (eMatch) {
      const pVar = eMatch[6];
      const patchedExpr = buildPatchedExec({
        oVar: eMatch[1],
        reqBodyVar: eMatch[2],
        modVar: eMatch[7],
        modelArg: eMatch[8],
      });

      out = out.replace(EXEC_ORIG_RE, (_full) => {
        const prefix = _full.slice(0, _full.lastIndexOf(`,${pVar}=`));
        return `${prefix},${pVar}=${patchedExpr}`;
      });
      appliedExec = true;
    }
  }

  return { out, appliedZ, appliedExec };
}

function isPatched(src) {
  return src.includes(Z_START) || src.includes(EXEC_START);
}

function stripPatchDirect(src) {
  let out = src;
  const zPatchedRe = new RegExp(escapeRe(Z_START) + "[\\s\\S]*?" + escapeRe(Z_END));
  if (zPatchedRe.test(out)) {
    throw new Error(
      "File .bak tidak ditemukan dan patch Z membutuhkan backup asli (.bak) atau update ulang paket 9router."
    );
  }
  out = out.replace(EXEC_PATCHED_RE, (_m, _c, modelArg, modVar, oVar) => `(0,${modVar}.$J)(${oVar},${modelArg})`);
  return out;
}

function verifyJsSyntax(filePath) {
  execFileSync(process.execPath, ["--check", filePath], { stdio: "pipe" });
}

function discoverTargetChunks(chunksDir) {
  if (!fs.existsSync(chunksDir)) {
    throw new Error(`Direktori chunks tidak ditemukan: ${chunksDir}`);
  }
  const files = fs
    .readdirSync(chunksDir)
    .filter((f) => /^\d+\.js$/.test(f))
    .sort((a, b) => (a === "9777.js" ? -1 : b === "9777.js" ? 1 : a.localeCompare(b)));

  const targets = [];
  for (const f of files) {
    const fullPath = path.join(chunksDir, f);
    const txt = fs.readFileSync(fullPath, "utf8");
    const hasZ = Z_ORIG_RE.test(txt) || txt.includes(Z_START);
    const hasExec = EXEC_ORIG_RE.test(txt) || txt.includes(EXEC_START);
    if (hasZ || hasExec) {
      targets.push({ file: f, fullPath, hasZ, hasExec });
    }
  }
  return targets;
}

function runPatch(chunksDir) {
  const targets = discoverTargetChunks(chunksDir);
  if (targets.length === 0) {
    throw new Error(
      `Target modul thinking-replay (71782) / AntigravityExecutor (59575) tidak ditemukan di: ${chunksDir}`
    );
  }

  let touched = 0;
  for (const t of targets) {
    const bakPath = `${t.fullPath}.bak`;
    const current = fs.readFileSync(t.fullPath, "utf8");
    const { out, appliedZ, appliedExec } = patchSource(current);

    if (!appliedZ && !appliedExec) {
      verifyJsSyntax(t.fullPath);
      console.log(`[INFO] Chunk ${t.file} sudah terpasang patch sebelumnya.`);
      continue;
    }

    if (!fs.existsSync(bakPath)) {
      fs.copyFileSync(t.fullPath, bakPath);
      console.log(`[OK] Backup asli dibuat: ${bakPath}`);
    } else {
      console.log(`[INFO] Backup asli sudah ada: ${bakPath}`);
    }

    fs.writeFileSync(t.fullPath, out, "utf8");
    try {
      verifyJsSyntax(t.fullPath);
    } catch (err) {
      if (fs.existsSync(bakPath)) {
        fs.copyFileSync(bakPath, t.fullPath);
      }
      throw new Error(`Verifikasi sintaks gagal pada ${t.file}, backup dipulihkan: ${err.message}`);
    }

    touched++;
    const tags = [appliedZ && "71782/Q.im", appliedExec && "AntigravityExecutor.transformRequest"]
      .filter(Boolean)
      .join(" + ");
    console.log(`[OK] Chunk ${t.file} berhasil dipatch (${tags}) & lolos node --check.`);
  }

  if (touched === 0) {
    console.log("[INFO] Semua target chunk sudah terpatch dan valid.");
  }
}

function runRollback(chunksDir) {
  const targets = discoverTargetChunks(chunksDir);
  if (targets.length === 0) {
    throw new Error(`Tidak ditemukan chunk target di: ${chunksDir}`);
  }

  for (const t of targets) {
    const bakPath = `${t.fullPath}.bak`;
    const current = fs.readFileSync(t.fullPath, "utf8");

    if (fs.existsSync(bakPath)) {
      const bakContent = fs.readFileSync(bakPath, "utf8");
      if (!isPatched(bakContent)) {
        fs.copyFileSync(bakPath, t.fullPath);
        verifyJsSyntax(t.fullPath);
        console.log(`[OK] Chunk ${t.file} dipulihkan dari backup asli: ${bakPath}`);
        continue;
      }
    }

    if (!isPatched(current)) {
      console.log(`[INFO] Chunk ${t.file} sudah dalam kondisi asli.`);
      continue;
    }

    const restored = stripPatchDirect(current);
    fs.writeFileSync(t.fullPath, restored, "utf8");
    verifyJsSyntax(t.fullPath);
    console.log(`[OK] Patch dihapus langsung dari chunk ${t.file}.`);
  }
}

function main() {
  const [command, chunksDir] = process.argv.slice(2);
  if (!command || !chunksDir) {
    console.error("Usage: node thought-signature-tool.js <patch|rollback> <path-to-server-chunks>");
    process.exit(1);
  }
  if (command === "patch") {
    runPatch(chunksDir);
  } else if (command === "rollback") {
    runRollback(chunksDir);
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

module.exports = {
  patchSource,
  isPatched,
  Z_START,
  Z_END,
  EXEC_START,
  EXEC_END,
};
