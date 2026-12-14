"""Makes extensions/GMVoxel/GMVoxel.js: the WebAssembly module (deflated, base64), tools/web/bridge.js and one function per export.

    python tools/web/make_web.py <GMVoxel.wasm>   writes GMVoxel.js (tools/web/build_wasm.sh calls it)
    python tools/web/make_web.py --yy              puts GMVoxel.js back into GMVoxel.yy (extgen's output has no HTML5)
"""
import base64, gzip, pathlib, re, sys, zlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
EXT = ROOT / 'source/GMVoxel_gml/extensions/GMVoxel'


def exports():
    text = (EXT / 'source/code_gen/native/GMVoxelInternal_exports.h').read_text(encoding='utf-8')
    for ret, name, params in re.findall(r'^GMEXPORT (double|char\*) (__EXT_NATIVE__\w+)\((.*?)\);', text, re.M):
        params = [p.strip().rsplit(' ', 1) for p in params.split(',') if p.strip()]
        yield ret, name, [(t, n) for t, n in params]


def function(ret, name, params):
    if name.endswith('_queue_buffer'):
        return f'function {name}(b, n) {{ return GMVoxel_wasm.queue(b, n); }}'
    if name.endswith('_invocation_handler'):
        return f'function {name}(b, n) {{ return GMVoxel_wasm.events(b, n); }}'
    names = [n for _, n in params]
    none = "''" if ret == 'char*' else '0'
    if names[:1] == ['__arg_buffer']:
        sig = 'b, n, r, m' if '__ret_buffer' in names else 'b, n'
        assert ret == 'double'
        return f'function {name}({sig}) {{ var e = GMVoxel_wasm.exports(); return e === null ? 0 : GMVoxel_wasm.packed(e.{name}, {sig}); }}'
    has_ret = '__ret_buffer' in names
    js, call = [], []
    for i, (t, n) in enumerate(params):
        v = chr(97 + i)
        js.append(v)
        call.append('GMVoxel_wasm.ret()' if n == '__ret_buffer' else f'GMVoxel_wasm.text({v}, {i})' if t == 'char*' else v if n.startswith('__ret') else f'GMVoxel_wasm.num({v})')
    expr = f'GMVoxel_wasm.exports().{name}({", ".join(call)})'
    if ret == 'char*':
        expr = f'GMVoxel_wasm.string({expr})'
    if has_ret:
        body = f'var v = {expr}; GMVoxel_wasm.result({js[-2]}, {js[-1]}); return v;'
    else:
        body = f'return {expr};'
    return f'function {name}({", ".join(js)}) {{ if (!GMVoxel_wasm.ready()) return {none}; {body} }}'


def make(wasm):
    data = pathlib.Path(wasm).read_bytes()
    out = (ROOT / 'tools/web/bridge.js').read_text(encoding='utf-8')
    out += '\n'.join(function(*e) for e in exports())
    packer = zlib.compressobj(9, zlib.DEFLATED, -15)
    packed = packer.compress(data) + packer.flush()
    out += "\n\nGMVoxel_wasm.load('" + base64.b64encode(packed).decode() + f"', {len(data)});\n"
    (EXT / 'GMVoxel.js').write_text(out, encoding='utf-8', newline='\n')
    print(f'GMVoxel.js: {len(out) / 1024:.0f} KB, {len(gzip.compress(out.encode(), 9)) / 1024:.0f} KB gzipped '
          f'(wasm alone {len(data) / 1024:.0f} KB, {len(gzip.compress(data, 9)) / 1024:.0f} KB gzipped)')


def yy():
    path = EXT / 'GMVoxel.yy'
    text = path.read_text(encoding='utf-8')
    if '"GMVoxel.js"' in text:
        return
    entry = '''
        {
          "$GMProxyFile": "",
          "%Name": "GMVoxel.js",
          "name": "GMVoxel.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },'''
    assert '"ProxyFiles": [' in text
    path.write_text(text.replace('"ProxyFiles": [', '"ProxyFiles": [' + entry, 1), encoding='utf-8', newline='\n')
    print('GMVoxel.js added to GMVoxel.yy')


if __name__ == '__main__':
    yy() if sys.argv[1:] == ['--yy'] else make(sys.argv[1])
