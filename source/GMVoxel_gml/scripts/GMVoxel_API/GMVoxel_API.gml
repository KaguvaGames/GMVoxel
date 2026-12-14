// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum VoxelError
{
    Ok = 0,
    InvalidHandle = -1,
    InvalidArgument = -2,
    OutOfMemory = -3,
    OutOfRange = -4,
    NoChunk = -5,
    BadData = -6,
    BufferTooSmall = -7,
    Busy = -8,
    WrongKind = -9
}

enum VoxelOption
{
    Greedy = 0,
    CornerShade = 1,
    SmoothLight = 2,
    Lighting = 3,
    SkyLight = 4,
    OpenSides = 5,
    OpenBottom = 6,
    WaitNeighbours = 7,
    ViewDistance = 8,
    Lod1 = 9,
    Lod2 = 10,
    Lod3 = 11,
    RightHanded = 12,
    AtlasColumns = 13,
    AtlasRows = 14,
    AtlasInset = 15,
    MinLight = 16,
    SideShade = 17,
    FrameBudget = 18
}

enum VoxelTypeField
{
    Render = 0,
    Shape = 1,
    TileRight = 2,
    TileLeft = 3,
    TileFront = 4,
    TileBack = 5,
    TileTop = 6,
    TileBottom = 7,
    Mask = 8,
    Filter = 9,
    Light = 10,
    CullSame = 11,
    CornerShade = 12,
    Extra = 13,
    Color = 14,
    Alpha = 15,
    Drop = 16
}

enum VoxelRender
{
    None = 0,
    Opaque = 1,
    Cutout = 2,
    Transparent = 3
}

enum VoxelFlood
{
    SameType = 0,
    Matching = 1,
    NotMatching = 2
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.VoxelHit}
 */
function VoxelHit() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2945372296;

    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.type = undefined;
    self.side = undefined;
    self.distance = undefined;
    self.hit_x = undefined;
    self.hit_y = undefined;
    self.hit_z = undefined;
    self.next_x = undefined;
    self.next_y = undefined;
    self.next_z = undefined;

}

/**
 * @returns {Struct.VoxelMove}
 */
function VoxelMove() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3742037870;

    self.x = undefined;
    self.y = undefined;
    self.z = undefined;
    self.blocked_x = undefined;
    self.blocked_y = undefined;
    self.blocked_z = undefined;
    self.on_ground = undefined;
    self.stepped = undefined;
    self.ground_type = undefined;

}

/**
 * @returns {Struct.VoxelInfo}
 */
function VoxelInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 182738899;

    self.threads = undefined;
    self.worlds = undefined;
    self.data = undefined;
    self.data_bytes = undefined;

}

/**
 * @returns {Struct.VoxelWorldInfo}
 */
function VoxelWorldInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2560959141;

    self.chunk_size = undefined;
    self.chunk_height = undefined;
    self.chunks = undefined;
    self.memory = undefined;
    self.waiting = undefined;
    self.jobs = undefined;
    self.job_time = undefined;
    self.vertex_size = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __VoxelHit_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.VoxelHit} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __VoxelHit_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: type, type: Float64
        if (!is_numeric(self.type)) show_error($"{_where} :: self.type expected number", true);
        buffer_write(_buffer, buffer_f64, self.type);

        // field: side, type: Float64
        if (!is_numeric(self.side)) show_error($"{_where} :: self.side expected number", true);
        buffer_write(_buffer, buffer_f64, self.side);

        // field: distance, type: Float64
        if (!is_numeric(self.distance)) show_error($"{_where} :: self.distance expected number", true);
        buffer_write(_buffer, buffer_f64, self.distance);

        // field: hit_x, type: Float64
        if (!is_numeric(self.hit_x)) show_error($"{_where} :: self.hit_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.hit_x);

        // field: hit_y, type: Float64
        if (!is_numeric(self.hit_y)) show_error($"{_where} :: self.hit_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.hit_y);

        // field: hit_z, type: Float64
        if (!is_numeric(self.hit_z)) show_error($"{_where} :: self.hit_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.hit_z);

        // field: next_x, type: Float64
        if (!is_numeric(self.next_x)) show_error($"{_where} :: self.next_x expected number", true);
        buffer_write(_buffer, buffer_f64, self.next_x);

        // field: next_y, type: Float64
        if (!is_numeric(self.next_y)) show_error($"{_where} :: self.next_y expected number", true);
        buffer_write(_buffer, buffer_f64, self.next_y);

        // field: next_z, type: Float64
        if (!is_numeric(self.next_z)) show_error($"{_where} :: self.next_z expected number", true);
        buffer_write(_buffer, buffer_f64, self.next_z);

    }
}

/**
 * @func __VoxelHit_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.VoxelHit}
 * @ignore
 */
function __VoxelHit_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new VoxelHit();
    with (_inst)
    {
        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: type, type: Float64
        self.type = buffer_read(_buffer, buffer_f64);

        // field: side, type: Float64
        self.side = buffer_read(_buffer, buffer_f64);

        // field: distance, type: Float64
        self.distance = buffer_read(_buffer, buffer_f64);

        // field: hit_x, type: Float64
        self.hit_x = buffer_read(_buffer, buffer_f64);

        // field: hit_y, type: Float64
        self.hit_y = buffer_read(_buffer, buffer_f64);

        // field: hit_z, type: Float64
        self.hit_z = buffer_read(_buffer, buffer_f64);

        // field: next_x, type: Float64
        self.next_x = buffer_read(_buffer, buffer_f64);

        // field: next_y, type: Float64
        self.next_y = buffer_read(_buffer, buffer_f64);

        // field: next_z, type: Float64
        self.next_z = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __VoxelMove_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.VoxelMove} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __VoxelMove_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: x, type: Float64
        if (!is_numeric(self.x)) show_error($"{_where} :: self.x expected number", true);
        buffer_write(_buffer, buffer_f64, self.x);

        // field: y, type: Float64
        if (!is_numeric(self.y)) show_error($"{_where} :: self.y expected number", true);
        buffer_write(_buffer, buffer_f64, self.y);

        // field: z, type: Float64
        if (!is_numeric(self.z)) show_error($"{_where} :: self.z expected number", true);
        buffer_write(_buffer, buffer_f64, self.z);

        // field: blocked_x, type: Bool
        if (!is_bool(self.blocked_x)) show_error($"{_where} :: self.blocked_x expected bool", true);
        buffer_write(_buffer, buffer_bool, self.blocked_x);

        // field: blocked_y, type: Bool
        if (!is_bool(self.blocked_y)) show_error($"{_where} :: self.blocked_y expected bool", true);
        buffer_write(_buffer, buffer_bool, self.blocked_y);

        // field: blocked_z, type: Bool
        if (!is_bool(self.blocked_z)) show_error($"{_where} :: self.blocked_z expected bool", true);
        buffer_write(_buffer, buffer_bool, self.blocked_z);

        // field: on_ground, type: Bool
        if (!is_bool(self.on_ground)) show_error($"{_where} :: self.on_ground expected bool", true);
        buffer_write(_buffer, buffer_bool, self.on_ground);

        // field: stepped, type: Bool
        if (!is_bool(self.stepped)) show_error($"{_where} :: self.stepped expected bool", true);
        buffer_write(_buffer, buffer_bool, self.stepped);

        // field: ground_type, type: Float64
        if (!is_numeric(self.ground_type)) show_error($"{_where} :: self.ground_type expected number", true);
        buffer_write(_buffer, buffer_f64, self.ground_type);

    }
}

/**
 * @func __VoxelMove_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.VoxelMove}
 * @ignore
 */
function __VoxelMove_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new VoxelMove();
    with (_inst)
    {
        // field: x, type: Float64
        self.x = buffer_read(_buffer, buffer_f64);

        // field: y, type: Float64
        self.y = buffer_read(_buffer, buffer_f64);

        // field: z, type: Float64
        self.z = buffer_read(_buffer, buffer_f64);

        // field: blocked_x, type: Bool
        self.blocked_x = bool(buffer_read(_buffer, buffer_bool));

        // field: blocked_y, type: Bool
        self.blocked_y = bool(buffer_read(_buffer, buffer_bool));

        // field: blocked_z, type: Bool
        self.blocked_z = bool(buffer_read(_buffer, buffer_bool));

        // field: on_ground, type: Bool
        self.on_ground = bool(buffer_read(_buffer, buffer_bool));

        // field: stepped, type: Bool
        self.stepped = bool(buffer_read(_buffer, buffer_bool));

        // field: ground_type, type: Float64
        self.ground_type = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __VoxelInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.VoxelInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __VoxelInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: threads, type: Float64
        if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
        buffer_write(_buffer, buffer_f64, self.threads);

        // field: worlds, type: Float64
        if (!is_numeric(self.worlds)) show_error($"{_where} :: self.worlds expected number", true);
        buffer_write(_buffer, buffer_f64, self.worlds);

        // field: data, type: Float64
        if (!is_numeric(self.data)) show_error($"{_where} :: self.data expected number", true);
        buffer_write(_buffer, buffer_f64, self.data);

        // field: data_bytes, type: Float64
        if (!is_numeric(self.data_bytes)) show_error($"{_where} :: self.data_bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.data_bytes);

    }
}

/**
 * @func __VoxelInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.VoxelInfo}
 * @ignore
 */
function __VoxelInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new VoxelInfo();
    with (_inst)
    {
        // field: threads, type: Float64
        self.threads = buffer_read(_buffer, buffer_f64);

        // field: worlds, type: Float64
        self.worlds = buffer_read(_buffer, buffer_f64);

        // field: data, type: Float64
        self.data = buffer_read(_buffer, buffer_f64);

        // field: data_bytes, type: Float64
        self.data_bytes = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __VoxelWorldInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.VoxelWorldInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __VoxelWorldInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: chunk_size, type: Float64
        if (!is_numeric(self.chunk_size)) show_error($"{_where} :: self.chunk_size expected number", true);
        buffer_write(_buffer, buffer_f64, self.chunk_size);

        // field: chunk_height, type: Float64
        if (!is_numeric(self.chunk_height)) show_error($"{_where} :: self.chunk_height expected number", true);
        buffer_write(_buffer, buffer_f64, self.chunk_height);

        // field: chunks, type: Float64
        if (!is_numeric(self.chunks)) show_error($"{_where} :: self.chunks expected number", true);
        buffer_write(_buffer, buffer_f64, self.chunks);

        // field: memory, type: Float64
        if (!is_numeric(self.memory)) show_error($"{_where} :: self.memory expected number", true);
        buffer_write(_buffer, buffer_f64, self.memory);

        // field: waiting, type: Float64
        if (!is_numeric(self.waiting)) show_error($"{_where} :: self.waiting expected number", true);
        buffer_write(_buffer, buffer_f64, self.waiting);

        // field: jobs, type: Float64
        if (!is_numeric(self.jobs)) show_error($"{_where} :: self.jobs expected number", true);
        buffer_write(_buffer, buffer_f64, self.jobs);

        // field: job_time, type: Float64
        if (!is_numeric(self.job_time)) show_error($"{_where} :: self.job_time expected number", true);
        buffer_write(_buffer, buffer_f64, self.job_time);

        // field: vertex_size, type: Float64
        if (!is_numeric(self.vertex_size)) show_error($"{_where} :: self.vertex_size expected number", true);
        buffer_write(_buffer, buffer_f64, self.vertex_size);

    }
}

/**
 * @func __VoxelWorldInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.VoxelWorldInfo}
 * @ignore
 */
function __VoxelWorldInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new VoxelWorldInfo();
    with (_inst)
    {
        // field: chunk_size, type: Float64
        self.chunk_size = buffer_read(_buffer, buffer_f64);

        // field: chunk_height, type: Float64
        self.chunk_height = buffer_read(_buffer, buffer_f64);

        // field: chunks, type: Float64
        self.chunks = buffer_read(_buffer, buffer_f64);

        // field: memory, type: Float64
        self.memory = buffer_read(_buffer, buffer_f64);

        // field: waiting, type: Float64
        self.waiting = buffer_read(_buffer, buffer_f64);

        // field: jobs, type: Float64
        self.jobs = buffer_read(_buffer, buffer_f64);

        // field: job_time, type: Float64
        self.job_time = buffer_read(_buffer, buffer_f64);

        // field: vertex_size, type: Float64
        self.vertex_size = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function voxel_get_version (no wrapper is required)


// Skipping function voxel_is_ready (no wrapper is required)


// Skipping function voxel_last_error_code (no wrapper is required)


// Skipping function voxel_last_error (no wrapper is required)


/**
 * @returns {Struct.VoxelInfo}
 */
function voxel_get_info()
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __voxel_get_info(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __VoxelInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function voxel_use_threads (no wrapper is required)


// Skipping function voxel_shutdown (no wrapper is required)


// Skipping function __voxel_frame (no wrapper is required)


// Skipping function voxel_world_create (no wrapper is required)


// Skipping function voxel_world_destroy (no wrapper is required)


// Skipping function voxel_world_clear (no wrapper is required)


// Skipping function voxel_world_set_option (no wrapper is required)


// Skipping function voxel_world_get_option (no wrapper is required)


// Skipping function voxel_world_set_layout (no wrapper is required)


// Skipping function voxel_world_get_layout (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Function} _callback
 * @returns {Real}
 */
function voxel_world_on_mesh(_world, _callback)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMVoxel_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _callback, type: optional<Function>
    if (is_undefined(_callback))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
        var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
        buffer_write(__args_buffer__, buffer_u64, _callback_handle);
    }

    var __return_value__ = __voxel_world_on_mesh(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function voxel_world_update (no wrapper is required)


// Skipping function voxel_world_finish (no wrapper is required)


// Skipping function voxel_world_remesh (no wrapper is required)


/**
 * @param {Real} _world
 * @returns {Struct.VoxelWorldInfo}
 */
function voxel_world_get_info(_world)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __voxel_world_get_info(_world, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __VoxelWorldInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function voxel_world_hash (no wrapper is required)


// Skipping function voxel_chunk_create (no wrapper is required)


// Skipping function voxel_chunk_exists (no wrapper is required)


// Skipping function voxel_chunk_remove (no wrapper is required)


// Skipping function voxel_chunk_remove_far (no wrapper is required)


// Skipping function voxel_chunk_count (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function voxel_chunk_list(_world, _buffer, _offset)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    var __return_value__ = __voxel_chunk_list(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function voxel_chunk_slot (no wrapper is required)


// Skipping function voxel_get (no wrapper is required)


// Skipping function voxel_set (no wrapper is required)


// Skipping function voxel_fill (no wrapper is required)


// Skipping function voxel_fill_sphere (no wrapper is required)


// Skipping function voxel_replace (no wrapper is required)


// Skipping function voxel_count (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Real} _x1
 * @param {Real} _y1
 * @param {Real} _z1
 * @param {Real} _x2
 * @param {Real} _y2
 * @param {Real} _z2
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _data_type
 * @returns {Real}
 */
function voxel_read_box(_world, _x1, _y1, _z1, _x2, _y2, _z2, _buffer, _offset, _data_type)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _x1, type: Float64
    if (!is_numeric(_x1)) show_error($"{_GMFUNCTION_} :: _x1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x1);

    // param: _y1, type: Float64
    if (!is_numeric(_y1)) show_error($"{_GMFUNCTION_} :: _y1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y1);

    // param: _z1, type: Float64
    if (!is_numeric(_z1)) show_error($"{_GMFUNCTION_} :: _z1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z1);

    // param: _x2, type: Float64
    if (!is_numeric(_x2)) show_error($"{_GMFUNCTION_} :: _x2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x2);

    // param: _y2, type: Float64
    if (!is_numeric(_y2)) show_error($"{_GMFUNCTION_} :: _y2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y2);

    // param: _z2, type: Float64
    if (!is_numeric(_z2)) show_error($"{_GMFUNCTION_} :: _z2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z2);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _data_type, type: Int32
    if (!is_numeric(_data_type)) show_error($"{_GMFUNCTION_} :: _data_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _data_type);

    var __return_value__ = __voxel_read_box(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Real} _x1
 * @param {Real} _y1
 * @param {Real} _z1
 * @param {Real} _x2
 * @param {Real} _y2
 * @param {Real} _z2
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _data_type
 * @returns {Real}
 */
function voxel_write_box(_world, _x1, _y1, _z1, _x2, _y2, _z2, _buffer, _offset, _data_type)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _x1, type: Float64
    if (!is_numeric(_x1)) show_error($"{_GMFUNCTION_} :: _x1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x1);

    // param: _y1, type: Float64
    if (!is_numeric(_y1)) show_error($"{_GMFUNCTION_} :: _y1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y1);

    // param: _z1, type: Float64
    if (!is_numeric(_z1)) show_error($"{_GMFUNCTION_} :: _z1 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z1);

    // param: _x2, type: Float64
    if (!is_numeric(_x2)) show_error($"{_GMFUNCTION_} :: _x2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x2);

    // param: _y2, type: Float64
    if (!is_numeric(_y2)) show_error($"{_GMFUNCTION_} :: _y2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y2);

    // param: _z2, type: Float64
    if (!is_numeric(_z2)) show_error($"{_GMFUNCTION_} :: _z2 expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z2);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _data_type, type: Int32
    if (!is_numeric(_data_type)) show_error($"{_GMFUNCTION_} :: _data_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _data_type);

    var __return_value__ = __voxel_write_box(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _width
 * @param {Real} _length
 * @param {Real} _bottom
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _data_type
 * @param {Real} _type
 * @returns {Real}
 */
function voxel_fill_heights(_world, _x, _y, _width, _length, _bottom, _buffer, _offset, _data_type, _type)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _length, type: Int32
    if (!is_numeric(_length)) show_error($"{_GMFUNCTION_} :: _length expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _length);

    // param: _bottom, type: Float64
    if (!is_numeric(_bottom)) show_error($"{_GMFUNCTION_} :: _bottom expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _bottom);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _data_type, type: Int32
    if (!is_numeric(_data_type)) show_error($"{_GMFUNCTION_} :: _data_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _data_type);

    // param: _type, type: Float64
    if (!is_numeric(_type)) show_error($"{_GMFUNCTION_} :: _type expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _type);

    var __return_value__ = __voxel_fill_heights(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function voxel_top (no wrapper is required)


// Skipping function voxel_copy (no wrapper is required)


// Skipping function voxel_paste (no wrapper is required)


/**
 * @param {Real} _width
 * @param {Real} _length
 * @param {Real} _height
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _data_type
 * @returns {Real}
 */
function voxel_clip_from_buffer(_width, _length, _height, _buffer, _offset, _data_type)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _width, type: Int32
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _width);

    // param: _length, type: Int32
    if (!is_numeric(_length)) show_error($"{_GMFUNCTION_} :: _length expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _length);

    // param: _height, type: Int32
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _height);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _data_type, type: Int32
    if (!is_numeric(_data_type)) show_error($"{_GMFUNCTION_} :: _data_type expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _data_type);

    var __return_value__ = __voxel_clip_from_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function voxel_clip_get (no wrapper is required)


// Skipping function voxel_clip_size (no wrapper is required)


// Skipping function voxel_clip_pack (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function voxel_clip_unpack(_buffer, _offset, _size)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    var __return_value__ = __voxel_clip_unpack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function voxel_changes_begin (no wrapper is required)


// Skipping function voxel_changes_end (no wrapper is required)


// Skipping function voxel_changes_count (no wrapper is required)


// Skipping function voxel_changes_apply (no wrapper is required)


/**
 * @param {Real} _changes
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function voxel_changes_read(_changes, _buffer, _offset)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _changes, type: Float64
    if (!is_numeric(_changes)) show_error($"{_GMFUNCTION_} :: _changes expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _changes);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    var __return_value__ = __voxel_changes_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function voxel_changes_pack (no wrapper is required)


/**
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function voxel_changes_unpack(_buffer, _offset, _size)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    var __return_value__ = __voxel_changes_unpack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function voxel_chunk_pack (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function voxel_chunk_unpack(_world, _buffer, _offset, _size)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    var __return_value__ = __voxel_chunk_unpack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Function} _callback
 * @returns {Real}
 */
function voxel_world_pack(_world, _callback)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMVoxel_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __voxel_world_pack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _world
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {Real} _size
 * @returns {Real}
 */
function voxel_world_unpack(_world, _buffer, _offset, _size)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    var __return_value__ = __voxel_world_unpack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function voxel_data_size (no wrapper is required)


/**
 * @param {Real} _data
 * @param {Real} _data_offset
 * @param {Real} _size
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function voxel_data_to_buffer(_data, _data_offset, _size, _buffer, _offset)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _data, type: Float64
    if (!is_numeric(_data)) show_error($"{_GMFUNCTION_} :: _data expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _data);

    // param: _data_offset, type: Float64
    if (!is_numeric(_data_offset)) show_error($"{_GMFUNCTION_} :: _data_offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _data_offset);

    // param: _size, type: Float64
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _size);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    var __return_value__ = __voxel_data_to_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function voxel_data_destroy (no wrapper is required)


// Skipping function voxel_data_hash (no wrapper is required)


// Skipping function voxel_mesh_chunk (no wrapper is required)


// Skipping function voxel_mesh_vertices (no wrapper is required)


// Skipping function voxel_type_set (no wrapper is required)


// Skipping function voxel_type_get (no wrapper is required)


// Skipping function voxel_shape_create (no wrapper is required)


// Skipping function voxel_shape_add_box (no wrapper is required)


// Skipping function voxel_shape_add_collision (no wrapper is required)


// Skipping function voxel_shape_add_cross (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Real} _shape
 * @param {Array[Real]} _points
 * @param {Real} _tile_side
 * @param {Real} _cull_side
 * @returns {Real}
 */
function voxel_shape_add_quad(_world, _shape, _points, _tile_side, _cull_side)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _shape, type: Int32
    if (!is_numeric(_shape)) show_error($"{_GMFUNCTION_} :: _shape expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _shape);

    // param: _points, type: Float64[]
    if (!is_array(_points)) show_error($"{_GMFUNCTION_} :: _points expected array", true);
    var __length__ = array_length(_points);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_points[_i])) show_error($"{_GMFUNCTION_} :: _points[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _points[_i]);
    }

    // param: _tile_side, type: Int32
    if (!is_numeric(_tile_side)) show_error($"{_GMFUNCTION_} :: _tile_side expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _tile_side);

    // param: _cull_side, type: Int32
    if (!is_numeric(_cull_side)) show_error($"{_GMFUNCTION_} :: _cull_side expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _cull_side);

    var __return_value__ = __voxel_shape_add_quad(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function voxel_shape_rotated (no wrapper is required)


// Skipping function voxel_get_sky_light (no wrapper is required)


// Skipping function voxel_get_block_light (no wrapper is required)


// Skipping function voxel_get_brightness (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _dx
 * @param {Real} _dy
 * @param {Real} _dz
 * @param {Real} _distance
 * @param {Real} _mask
 * @returns {Struct.VoxelHit}
 */
function voxel_raycast(_world, _x, _y, _z, _dx, _dy, _dz, _distance, _mask)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _dx, type: Float64
    if (!is_numeric(_dx)) show_error($"{_GMFUNCTION_} :: _dx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dx);

    // param: _dy, type: Float64
    if (!is_numeric(_dy)) show_error($"{_GMFUNCTION_} :: _dy expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dy);

    // param: _dz, type: Float64
    if (!is_numeric(_dz)) show_error($"{_GMFUNCTION_} :: _dz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dz);

    // param: _distance, type: Float64
    if (!is_numeric(_distance)) show_error($"{_GMFUNCTION_} :: _distance expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _distance);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __voxel_raycast(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __VoxelHit_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _world
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _width
 * @param {Real} _length
 * @param {Real} _height
 * @param {Real} _dx
 * @param {Real} _dy
 * @param {Real} _dz
 * @param {Real} _mask
 * @returns {Struct.VoxelHit}
 */
function voxel_sweep_box(_world, _x, _y, _z, _width, _length, _height, _dx, _dy, _dz, _mask)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _width, type: Float64
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _width);

    // param: _length, type: Float64
    if (!is_numeric(_length)) show_error($"{_GMFUNCTION_} :: _length expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _length);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _dx, type: Float64
    if (!is_numeric(_dx)) show_error($"{_GMFUNCTION_} :: _dx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dx);

    // param: _dy, type: Float64
    if (!is_numeric(_dy)) show_error($"{_GMFUNCTION_} :: _dy expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dy);

    // param: _dz, type: Float64
    if (!is_numeric(_dz)) show_error($"{_GMFUNCTION_} :: _dz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dz);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __voxel_sweep_box(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __VoxelHit_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

/**
 * @param {Real} _world
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _width
 * @param {Real} _length
 * @param {Real} _height
 * @param {Real} _dx
 * @param {Real} _dy
 * @param {Real} _dz
 * @param {Real} _step_height
 * @param {Real} _mask
 * @returns {Struct.VoxelMove}
 */
function voxel_move_box(_world, _x, _y, _z, _width, _length, _height, _dx, _dy, _dz, _step_height, _mask)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _width, type: Float64
    if (!is_numeric(_width)) show_error($"{_GMFUNCTION_} :: _width expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _width);

    // param: _length, type: Float64
    if (!is_numeric(_length)) show_error($"{_GMFUNCTION_} :: _length expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _length);

    // param: _height, type: Float64
    if (!is_numeric(_height)) show_error($"{_GMFUNCTION_} :: _height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _height);

    // param: _dx, type: Float64
    if (!is_numeric(_dx)) show_error($"{_GMFUNCTION_} :: _dx expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dx);

    // param: _dy, type: Float64
    if (!is_numeric(_dy)) show_error($"{_GMFUNCTION_} :: _dy expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dy);

    // param: _dz, type: Float64
    if (!is_numeric(_dz)) show_error($"{_GMFUNCTION_} :: _dz expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _dz);

    // param: _step_height, type: Float64
    if (!is_numeric(_step_height)) show_error($"{_GMFUNCTION_} :: _step_height expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _step_height);

    // param: _mask, type: Float64
    if (!is_numeric(_mask)) show_error($"{_GMFUNCTION_} :: _mask expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _mask);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __voxel_move_box(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    if (buffer_read(__ret_buffer__, buffer_bool))
    {
        __result__ = __VoxelMove_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    }
    else
    {
        __result__ = undefined;
    }
    return __result__;
}

// Skipping function voxel_box_free (no wrapper is required)


// Skipping function voxel_flood (no wrapper is required)


// Skipping function voxel_flood_complete (no wrapper is required)


/**
 * @param {Real} _world
 * @param {Array[Real]} _matrix
 * @param {Real} _x
 * @param {Real} _y
 * @param {Real} _z
 * @param {Real} _distance
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Real}
 */
function voxel_visible(_world, _matrix, _x, _y, _z, _distance, _buffer, _offset)
{
    var __available__ = __GMVoxel_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _world, type: Float64
    if (!is_numeric(_world)) show_error($"{_GMFUNCTION_} :: _world expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _world);

    // param: _matrix, type: Float64[]
    if (!is_array(_matrix)) show_error($"{_GMFUNCTION_} :: _matrix expected array", true);
    var __length__ = array_length(_matrix);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_numeric(_matrix[_i])) show_error($"{_GMFUNCTION_} :: _matrix[_i] expected number", true);
        buffer_write(__args_buffer__, buffer_f64, _matrix[_i]);
    }

    // param: _x, type: Float64
    if (!is_numeric(_x)) show_error($"{_GMFUNCTION_} :: _x expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _x);

    // param: _y, type: Float64
    if (!is_numeric(_y)) show_error($"{_GMFUNCTION_} :: _y expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _y);

    // param: _z, type: Float64
    if (!is_numeric(_z)) show_error($"{_GMFUNCTION_} :: _z expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _z);

    // param: _distance, type: Float64
    if (!is_numeric(_distance)) show_error($"{_GMFUNCTION_} :: _distance expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _distance);

    // param: _buffer, type: Buffer
    if (!buffer_exists(_buffer)) show_error($"{_GMFUNCTION_} :: _buffer expected Id.Buffer", true);
    __GMVoxel_queue_buffer(buffer_get_address(_buffer), buffer_get_size(_buffer));

    // param: _offset, type: Float64
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _offset);

    var __return_value__ = __voxel_visible(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/// @ignore
function __GMVoxel_get_decoders()
{
    static __decoders__ = [
        __VoxelHit_decode,
        __VoxelMove_decode,
        __VoxelInfo_decode,
        __VoxelWorldInfo_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMVoxel_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMVoxel_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMVoxel_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMVoxel_is_available()
{
    static __available__ = extension_exists("GMVoxel");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export VoxelError, VoxelOption, VoxelTypeField, VoxelRender, VoxelFlood, VoxelHit, VoxelMove, VoxelInfo, VoxelWorldInfo, voxel_get_info, voxel_world_on_mesh, voxel_world_get_info, voxel_chunk_list, voxel_read_box, voxel_write_box, voxel_fill_heights, voxel_clip_from_buffer, voxel_clip_unpack, voxel_changes_read, voxel_changes_unpack, voxel_chunk_unpack, voxel_world_pack, voxel_world_unpack, voxel_data_to_buffer, voxel_shape_add_quad, voxel_raycast, voxel_sweep_box, voxel_move_box, voxel_visible
