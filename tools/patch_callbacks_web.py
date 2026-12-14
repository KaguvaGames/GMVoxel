"""Run after every extgen run (tools/mac/extgen.sh does): callbacks on HTML5.

GMVoxel_API.gml gives ExtensionCore the extension function __GMVoxel_invocation_handler as a value, which is undefined in a browser,
and strings that JavaScript wrote read as "" because GameMaker's used size of the buffer never moved."""
import pathlib

p = pathlib.Path(__file__).resolve().parents[1] / 'source/GMVoxel_gml/scripts/GMVoxel_API/GMVoxel_API.gml'
t = p.read_text(encoding='utf-8')
old = 'new __GMNativeFunctionDispatcher(__GMVoxel_invocation_handler, __GMVoxel_get_decoders());'
new = '''new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMVoxel_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMVoxel_get_decoders());'''
if old in t:
    p.write_text(t.replace(old, new), encoding='utf-8', newline='\n')
    print('patched: GMVoxel_API.gml')
elif 'patch_callbacks_web' not in t:
    raise SystemExit('extgen changed the code this patches')
