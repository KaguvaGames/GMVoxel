// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMVoxelInternal_native.h"
#include "GMVoxelInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMVoxel_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMVoxel_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__voxel_get_version()
{
    static std::string __result;
    __result = voxel_get_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__voxel_is_ready()
{
    auto&& __result = voxel_is_ready();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_last_error_code()
{
    auto&& __result = voxel_last_error_code();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__voxel_last_error()
{
    static std::string __result;
    __result = voxel_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__voxel_get_info(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = voxel_get_info();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct VoxelInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__voxel_use_threads(double use)
{
    auto&& __result = voxel_use_threads(static_cast<bool>(use));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_shutdown()
{
    voxel_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE____voxel_frame()
{
    auto&& __result = __voxel_frame();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_create(double size, double height)
{
    auto&& __result = voxel_world_create(static_cast<std::int32_t>(size), static_cast<std::int32_t>(height));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_destroy(double world)
{
    auto&& __result = voxel_world_destroy(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_clear(double world)
{
    auto&& __result = voxel_world_clear(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_set_option(double world, double option, double value)
{
    auto&& __result = voxel_world_set_option(static_cast<double>(world), static_cast<std::int32_t>(option), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_get_option(double world, double option)
{
    auto&& __result = voxel_world_get_option(static_cast<double>(world), static_cast<std::int32_t>(option));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_set_layout(double world, char* layout)
{
    auto&& __result = voxel_world_set_layout(static_cast<double>(world), layout);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__voxel_world_get_layout(double world)
{
    static std::string __result;
    __result = voxel_world_get_layout(static_cast<double>(world));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__voxel_world_on_mesh(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: optional<Function>
    std::optional<gm::wire::GMFunction> callback = std::nullopt;
    if (gm::wire::codec::readValue<bool>(__br))
    {
        callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);
    }

    auto&& __result = voxel_world_on_mesh(world, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_update(double world, double x, double y, double z)
{
    auto&& __result = voxel_world_update(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_finish(double world, double milliseconds)
{
    auto&& __result = voxel_world_finish(static_cast<double>(world), static_cast<double>(milliseconds));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_remesh(double world)
{
    auto&& __result = voxel_world_remesh(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_get_info(double world, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = voxel_world_get_info(static_cast<double>(world));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct VoxelWorldInfo>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__voxel_world_hash(double world)
{
    static std::string __result;
    __result = voxel_world_hash(static_cast<double>(world));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__voxel_chunk_create(double world, double cx, double cy, double cz)
{
    auto&& __result = voxel_chunk_create(static_cast<double>(world), static_cast<std::int32_t>(cx), static_cast<std::int32_t>(cy), static_cast<std::int32_t>(cz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_chunk_exists(double world, double cx, double cy, double cz)
{
    auto&& __result = voxel_chunk_exists(static_cast<double>(world), static_cast<std::int32_t>(cx), static_cast<std::int32_t>(cy), static_cast<std::int32_t>(cz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_chunk_remove(double world, double cx, double cy, double cz)
{
    auto&& __result = voxel_chunk_remove(static_cast<double>(world), static_cast<std::int32_t>(cx), static_cast<std::int32_t>(cy), static_cast<std::int32_t>(cz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_chunk_remove_far(double world, double x, double y, double distance)
{
    auto&& __result = voxel_chunk_remove_far(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(distance));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_chunk_count(double world)
{
    auto&& __result = voxel_chunk_count(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_chunk_list(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_chunk_list(world, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_chunk_slot(double world, double cx, double cy, double cz)
{
    auto&& __result = voxel_chunk_slot(static_cast<double>(world), static_cast<std::int32_t>(cx), static_cast<std::int32_t>(cy), static_cast<std::int32_t>(cz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_get(double world, double x, double y, double z)
{
    auto&& __result = voxel_get(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_set(double world, double x, double y, double z, double type)
{
    auto&& __result = voxel_set(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(type));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_fill(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type)
{
    auto&& __result = voxel_fill(static_cast<double>(world), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2), static_cast<double>(type));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_fill_sphere(double world, double x, double y, double z, double radius, double type)
{
    auto&& __result = voxel_fill_sphere(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(radius), static_cast<double>(type));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_replace(double world, double x1, double y1, double z1, double x2, double y2, double z2, double from, double to)
{
    auto&& __result = voxel_replace(static_cast<double>(world), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2), static_cast<double>(from), static_cast<double>(to));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_count(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type)
{
    auto&& __result = voxel_count(static_cast<double>(world), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2), static_cast<double>(type));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_read_box(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: x1, type: Float64
    double x1 = gm::wire::codec::readValue<double>(__br);

    // field: y1, type: Float64
    double y1 = gm::wire::codec::readValue<double>(__br);

    // field: z1, type: Float64
    double z1 = gm::wire::codec::readValue<double>(__br);

    // field: x2, type: Float64
    double x2 = gm::wire::codec::readValue<double>(__br);

    // field: y2, type: Float64
    double y2 = gm::wire::codec::readValue<double>(__br);

    // field: z2, type: Float64
    double z2 = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: data_type, type: Int32
    std::int32_t data_type = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = voxel_read_box(world, x1, y1, z1, x2, y2, z2, buffer, offset, data_type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_write_box(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: x1, type: Float64
    double x1 = gm::wire::codec::readValue<double>(__br);

    // field: y1, type: Float64
    double y1 = gm::wire::codec::readValue<double>(__br);

    // field: z1, type: Float64
    double z1 = gm::wire::codec::readValue<double>(__br);

    // field: x2, type: Float64
    double x2 = gm::wire::codec::readValue<double>(__br);

    // field: y2, type: Float64
    double y2 = gm::wire::codec::readValue<double>(__br);

    // field: z2, type: Float64
    double z2 = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: data_type, type: Int32
    std::int32_t data_type = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = voxel_write_box(world, x1, y1, z1, x2, y2, z2, buffer, offset, data_type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_fill_heights(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: length, type: Int32
    std::int32_t length = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: bottom, type: Float64
    double bottom = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: data_type, type: Int32
    std::int32_t data_type = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: type, type: Float64
    double type = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_fill_heights(world, x, y, width, length, bottom, buffer, offset, data_type, type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_top(double world, double x, double y, double mask, double below)
{
    auto&& __result = voxel_top(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(mask), static_cast<double>(below));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_copy(double world, double x1, double y1, double z1, double x2, double y2, double z2)
{
    auto&& __result = voxel_copy(static_cast<double>(world), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_paste(double world, double clip, double x, double y, double z, double turns, double skip_air)
{
    auto&& __result = voxel_paste(static_cast<double>(world), static_cast<double>(clip), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<std::int32_t>(turns), static_cast<bool>(skip_air));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_clip_from_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: width, type: Int32
    std::int32_t width = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: length, type: Int32
    std::int32_t length = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: height, type: Int32
    std::int32_t height = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: data_type, type: Int32
    std::int32_t data_type = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = voxel_clip_from_buffer(width, length, height, buffer, offset, data_type);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_clip_get(double clip, double x, double y, double z)
{
    auto&& __result = voxel_clip_get(static_cast<double>(clip), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_clip_size(double clip, double axis)
{
    auto&& __result = voxel_clip_size(static_cast<double>(clip), static_cast<std::int32_t>(axis));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_clip_pack(double clip)
{
    auto&& __result = voxel_clip_pack(static_cast<double>(clip));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_clip_unpack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_clip_unpack(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_changes_begin(double world)
{
    auto&& __result = voxel_changes_begin(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_changes_end(double world)
{
    auto&& __result = voxel_changes_end(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_changes_count(double changes)
{
    auto&& __result = voxel_changes_count(static_cast<double>(changes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_changes_apply(double world, double changes, double undo)
{
    auto&& __result = voxel_changes_apply(static_cast<double>(world), static_cast<double>(changes), static_cast<bool>(undo));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_changes_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: changes, type: Float64
    double changes = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_changes_read(changes, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_changes_pack(double changes)
{
    auto&& __result = voxel_changes_pack(static_cast<double>(changes));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_changes_unpack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_changes_unpack(buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_chunk_pack(double world, double cx, double cy, double cz)
{
    auto&& __result = voxel_chunk_pack(static_cast<double>(world), static_cast<std::int32_t>(cx), static_cast<std::int32_t>(cy), static_cast<std::int32_t>(cz));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_chunk_unpack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_chunk_unpack(world, buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_pack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = voxel_world_pack(world, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_world_unpack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_world_unpack(world, buffer, offset, size);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_data_size(double data)
{
    auto&& __result = voxel_data_size(static_cast<double>(data));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_data_to_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: data, type: Float64
    double data = gm::wire::codec::readValue<double>(__br);

    // field: data_offset, type: Float64
    double data_offset = gm::wire::codec::readValue<double>(__br);

    // field: size, type: Float64
    double size = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_data_to_buffer(data, data_offset, size, buffer, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_data_destroy(double data)
{
    auto&& __result = voxel_data_destroy(static_cast<double>(data));
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__voxel_data_hash(double data)
{
    static std::string __result;
    __result = voxel_data_hash(static_cast<double>(data));
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__voxel_mesh_chunk(double world, double cx, double cy, double cz, double lod)
{
    auto&& __result = voxel_mesh_chunk(static_cast<double>(world), static_cast<std::int32_t>(cx), static_cast<std::int32_t>(cy), static_cast<std::int32_t>(cz), static_cast<std::int32_t>(lod));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_mesh_vertices(double mesh, double layer)
{
    auto&& __result = voxel_mesh_vertices(static_cast<double>(mesh), static_cast<std::int32_t>(layer));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_type_set(double world, double type, double field, double value)
{
    auto&& __result = voxel_type_set(static_cast<double>(world), static_cast<double>(type), static_cast<std::int32_t>(field), static_cast<double>(value));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_type_get(double world, double type, double field)
{
    auto&& __result = voxel_type_get(static_cast<double>(world), static_cast<double>(type), static_cast<std::int32_t>(field));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_shape_create(double world)
{
    auto&& __result = voxel_shape_create(static_cast<double>(world));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_shape_add_box(double world, double shape, double x1, double y1, double z1, double x2, double y2, double z2)
{
    auto&& __result = voxel_shape_add_box(static_cast<double>(world), static_cast<std::int32_t>(shape), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_shape_add_collision(double world, double shape, double x1, double y1, double z1, double x2, double y2, double z2)
{
    auto&& __result = voxel_shape_add_collision(static_cast<double>(world), static_cast<std::int32_t>(shape), static_cast<double>(x1), static_cast<double>(y1), static_cast<double>(z1), static_cast<double>(x2), static_cast<double>(y2), static_cast<double>(z2));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_shape_add_cross(double world, double shape)
{
    auto&& __result = voxel_shape_add_cross(static_cast<double>(world), static_cast<std::int32_t>(shape));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_shape_add_quad(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: shape, type: Int32
    std::int32_t shape = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: points, type: Float64[]
    std::vector<double> points = gm::wire::codec::readVector<double>(__br);

    // field: tile_side, type: Int32
    std::int32_t tile_side = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: cull_side, type: Int32
    std::int32_t cull_side = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = voxel_shape_add_quad(world, shape, points, tile_side, cull_side);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_shape_rotated(double world, double shape, double turns)
{
    auto&& __result = voxel_shape_rotated(static_cast<double>(world), static_cast<std::int32_t>(shape), static_cast<std::int32_t>(turns));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_get_sky_light(double world, double x, double y, double z)
{
    auto&& __result = voxel_get_sky_light(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_get_block_light(double world, double x, double y, double z)
{
    auto&& __result = voxel_get_block_light(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_get_brightness(double world, double x, double y, double z, double sky)
{
    auto&& __result = voxel_get_brightness(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(sky));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_raycast(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: dx, type: Float64
    double dx = gm::wire::codec::readValue<double>(__br);

    // field: dy, type: Float64
    double dy = gm::wire::codec::readValue<double>(__br);

    // field: dz, type: Float64
    double dz = gm::wire::codec::readValue<double>(__br);

    // field: distance, type: Float64
    double distance = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_raycast(world, x, y, z, dx, dy, dz, distance, mask);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct VoxelHit>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__voxel_sweep_box(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Float64
    double width = gm::wire::codec::readValue<double>(__br);

    // field: length, type: Float64
    double length = gm::wire::codec::readValue<double>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: dx, type: Float64
    double dx = gm::wire::codec::readValue<double>(__br);

    // field: dy, type: Float64
    double dy = gm::wire::codec::readValue<double>(__br);

    // field: dz, type: Float64
    double dz = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_sweep_box(world, x, y, z, width, length, height, dx, dy, dz, mask);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct VoxelHit>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__voxel_move_box(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: width, type: Float64
    double width = gm::wire::codec::readValue<double>(__br);

    // field: length, type: Float64
    double length = gm::wire::codec::readValue<double>(__br);

    // field: height, type: Float64
    double height = gm::wire::codec::readValue<double>(__br);

    // field: dx, type: Float64
    double dx = gm::wire::codec::readValue<double>(__br);

    // field: dy, type: Float64
    double dy = gm::wire::codec::readValue<double>(__br);

    // field: dz, type: Float64
    double dz = gm::wire::codec::readValue<double>(__br);

    // field: step_height, type: Float64
    double step_height = gm::wire::codec::readValue<double>(__br);

    // field: mask, type: Float64
    double mask = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_move_box(world, x, y, z, width, length, height, dx, dy, dz, step_height, mask);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: optional<struct VoxelMove>
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__voxel_box_free(double world, double x, double y, double z, double width, double length, double height, double mask)
{
    auto&& __result = voxel_box_free(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<double>(width), static_cast<double>(length), static_cast<double>(height), static_cast<double>(mask));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_flood(double world, double x, double y, double z, double mode, double mask, double distance, double limit)
{
    auto&& __result = voxel_flood(static_cast<double>(world), static_cast<double>(x), static_cast<double>(y), static_cast<double>(z), static_cast<std::int32_t>(mode), static_cast<double>(mask), static_cast<double>(distance), static_cast<double>(limit));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_flood_complete(double flood)
{
    auto&& __result = voxel_flood_complete(static_cast<double>(flood));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__voxel_visible(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: world, type: Float64
    double world = gm::wire::codec::readValue<double>(__br);

    // field: matrix, type: Float64[]
    std::vector<double> matrix = gm::wire::codec::readVector<double>(__br);

    // field: x, type: Float64
    double x = gm::wire::codec::readValue<double>(__br);

    // field: y, type: Float64
    double y = gm::wire::codec::readValue<double>(__br);

    // field: z, type: Float64
    double z = gm::wire::codec::readValue<double>(__br);

    // field: distance, type: Float64
    double distance = gm::wire::codec::readValue<double>(__br);

    // field: buffer, type: Buffer
    gm::wire::GMBuffer buffer = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Float64
    double offset = gm::wire::codec::readValue<double>(__br);

    auto&& __result = voxel_visible(world, matrix, x, y, z, distance, buffer, offset);
    return static_cast<double>(__result);
}

