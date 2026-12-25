#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""文档/代码一致性静态检查（无第三方依赖）。

检查内容：
1. 源码 @WebServlet 的 URL 路径 ↔ docs/设计/接口清单.md §2 接口表逐条对照；
2. 每个路径的 doGet/doPost 方法 ↔ 文档的方法组合对照；
3. Servlet 源码中不允许 import / 使用 com.classscore.dao.*（分层违规）；
4. Service 源码中不允许 import com.classscore.servlet.*（反向依赖）；
5. README 中的仓库地址、学号姓名占位符检查；
6. Java 源文件数（39）与架构文档中的“39 个 .java”一致。

运行：python tests/consistency_check.py   （在项目根目录）
"""
import re
import sys
from pathlib import Path

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

ROOT = Path(__file__).resolve().parents[1]
SERVLET_DIR = ROOT / "src" / "com" / "classscore" / "servlet"
SERVICE_DIR = ROOT / "src" / "com" / "classscore" / "service"
DOC_API = ROOT / "docs" / "设计" / "接口清单.md"
DOC_ARCH = ROOT / "docs" / "设计" / "架构设计说明书.md"
README = ROOT / "README.md"

passed = 0
failed = 0


def check(ok, title, detail=""):
    global passed, failed
    if ok:
        passed += 1
        print("PASS %s%s" % (title, (" | " + detail) if detail else ""))
    else:
        failed += 1
        print("FAIL %s%s" % (title, (" | " + detail) if detail else ""))


def read(p):
    return p.read_text(encoding="utf-8-sig")


# ---------------------------------------------------------------- 1. servlet
servlets = {}
for f in SERVLET_DIR.rglob("*.java"):
    src = read(f)
    m = re.search(r"@WebServlet\s*\([^)]*urlPatterns\s*=\s*\"([^\"]+)\"", src)
    if not m:
        continue
    cls = re.search(r"(?:public\s+)?class\s+(\w+)", src)
    methods = re.findall(r"\bvoid\s+(doGet|doPost|doPut|doDelete)\s*\(", src)
    servlets[m.group(1)] = {
        "file": f.name,
        "class": cls.group(1) if cls else "?",
        "methods": sorted(set(methods)),
    }

check(len(servlets) == 10, "源码 @WebServlet 路径数为 10", "实际 %d：%s" % (len(servlets), ", ".join(sorted(servlets))))

# ---------------------------------------------------------------- 2. doc table
api_doc = read(DOC_API)
doc_pairs = set()
for line in api_doc.splitlines():
    if not line.startswith("|"):
        continue
    parts = [x.strip() for x in line.strip().strip("|").split("|")]
    if len(parts) < 5 or parts[1] not in ("GET", "POST", "PUT", "DELETE"):
        continue
    if parts[2].startswith("`/") and parts[2].endswith("`"):
        doc_pairs.add((parts[1], parts[2].strip("`")))

code_pairs = set()
for url, info in servlets.items():
    for mth in info["methods"]:
        code_pairs.add(("GET" if mth == "doGet" else "POST" if mth == "doPost" else mth[2:].upper(), url))

missing = sorted(code_pairs - doc_pairs)
extra = sorted(doc_pairs - code_pairs)
check(not missing, "源码的 方法+路径 组合在接口清单中全部有记录", "缺少 %s" % missing if missing else "")
check(not extra, "接口清单中的 方法+路径 组合在源码中全部存在", "多出 %s" % extra if extra else "")
check(len(doc_pairs) == 14, "接口清单的 方法+路径 组合数为 14", "实际 %d" % len(doc_pairs))

# servlet class names mentioned in interface doc
not_mentioned = sorted(v["class"] for v in servlets.values() if v["class"] not in api_doc)
check(not not_mentioned, "接口清单提到了全部 Servlet 类名", "缺少 %s" % not_mentioned if not_mentioned else "")

# ---------------------------------------------------------------- 3. dependency
bad_imports = []
for f in SERVLET_DIR.rglob("*.java"):
    src = read(f)
    if re.search(r"^\s*import\s+com\.classscore\.dao\.", src, re.M) or re.search(r"\b\w+Dao\b", src):
        bad_imports.append(f.name)
check(not bad_imports, "Servlet 层没有 import/引用 com.classscore.dao.*（分层违规为 0）", "违规 %s" % bad_imports if bad_imports else "0 个文件")

reverse = []
for f in SERVICE_DIR.glob("*.java"):
    if re.search(r"^\s*import\s+com\.classscore\.servlet\.", read(f), re.M):
        reverse.append(f.name)
check(not reverse, "Service 层没有反向 import Servlet", "违规 %s" % reverse if reverse else "")

# ---------------------------------------------------------------- 4. README
readme = read(README)
check("待填" not in readme, "README 已无“待填”占位")
check("24110741039" in readme and "吴俊杰" in readme, "README 已填学号 24110741039 / 姓名 吴俊杰")
check("github.com/WJJ822/javaee-cd-2026-24110741039-wujunjie" in readme, "README 仓库 URL 已指向新仓库")
check("ScoreClassManager" not in readme.replace("ClassScoreManager", ""), "README 不再把旧仓库 URL 当作当前仓库")
check("h2-console" in readme, "README 快速开始包含 H2 控制台入口说明")

# ---------------------------------------------------------------- 5. counts
java_files = list((ROOT / "src").rglob("*.java"))
check(len(java_files) == 39, "Java 源文件数为 39", "实际 %d" % len(java_files))
check("39 个 .java" in read(DOC_ARCH), "架构设计说明书包含 39 个 .java 的全量类清单")

print("")
print("CONSISTENCY RESULT pass=%d fail=%d total=%d" % (passed, failed, passed + failed))
sys.exit(0 if failed == 0 else 1)
