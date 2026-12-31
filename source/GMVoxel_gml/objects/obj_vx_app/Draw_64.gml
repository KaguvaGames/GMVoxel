if (show) exit;
if (scene != undefined) scene.draw();
for (var _i = 0; _i < array_length(names); _i++)
{
    var _w = DEMO_W / array_length(names), _x = _i * _w;
    draw_set_color(_i == page ? #2f6f8f : #26313d);
    draw_rectangle(_x + 2, 4, _x + _w - 3, 40, false);
    demo_text(_x + 14, 13, names[_i]);
}
if (!voxel_is_ready()) { demo_text(24, 60, "loading..."); exit; }
if (page == 1)
{
    var _t = global.vt_state, _n = array_length(_t.lines);
    demo_text(24, 56, $"{_t.passed} passed, {_t.failed} failed{_t.done ? "" : ", testing " + _t.part}", _t.failed == 0 ? #81b29a : #e07a5f, 1.4);
    for (var _i = max(0, _n - 27); _i < _n; _i++) demo_text(24, 96 + (_i - max(0, _n - 27)) * 22, _t.lines[_i], #c9d6e2);
}
if (page == 2) { demo_text(24, 56, "GMVoxel and plain GML", c_white, 1.4); bench.draw(); }
