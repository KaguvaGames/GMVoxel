# Adds the extension GMJobs to a COPY of the demo, so that its self-test runs on threads.
#     python tools/with_gmjobs.py <GMJobs' project folder> <copy of source/GMVoxel_gml>
import pathlib, re, shutil, sys
jobs, proj = map(pathlib.Path, sys.argv[1:3])
for d in ("extensions/GMJobs", "scripts/GMJobs_API", "scripts/GMJobs_Tools"):
    shutil.rmtree(proj / d, ignore_errors=True)
    shutil.copytree(jobs / d, proj / d, ignore=shutil.ignore_patterns("source"))
for yy in proj.glob("*/GMJobs*/GMJobs*.yy"):
    s = yy.read_text(encoding="utf8")
    s = re.sub(r'"parent":\s*\{[^}]*\}', '"parent":{"name":"GMVoxel","path":"folders/GMVoxel.yy",}', s)
    yy.write_text(s, encoding="utf8", newline="\n")
yyp = proj / "GMVoxel.yyp"
s = yyp.read_text(encoding="utf8")
new = "".join('    {"id":{"name":"%s","path":"%s/%s/%s.yy",},},\n' % (n, k, n, n) for k, n in (("extensions", "GMJobs"), ("scripts", "GMJobs_API"), ("scripts", "GMJobs_Tools")))
at = s.index('    {"id":{"name":"GMVoxel",')
if '"name":"GMJobs"' not in s:
    yyp.write_text(s[:at] + new + s[at:], encoding="utf8", newline="\n")
print("GMJobs added to", proj)
