// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class VoxelError : std::int32_t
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
    };

    enum class VoxelOption : std::int32_t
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
    };

    enum class VoxelTypeField : std::int32_t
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
    };

    enum class VoxelRender : std::int32_t
    {
        None = 0,
        Opaque = 1,
        Cutout = 2,
        Transparent = 3
    };

    enum class VoxelFlood : std::int32_t
    {
        SameType = 0,
        Matching = 1,
        NotMatching = 2
    };

}


namespace gm_structs
{
    struct VoxelHit;
    struct VoxelMove;
    struct VoxelInfo;
    struct VoxelWorldInfo;

    struct VoxelHit
    {
        double x;
        double y;
        double z;
        double type;
        double side;
        double distance;
        double hit_x;
        double hit_y;
        double hit_z;
        double next_x;
        double next_y;
        double next_z;
    };

    struct VoxelMove
    {
        double x;
        double y;
        double z;
        bool blocked_x;
        bool blocked_y;
        bool blocked_z;
        bool on_ground;
        bool stepped;
        double ground_type;
    };

    struct VoxelInfo
    {
        double threads;
        double worlds;
        double data;
        double data_bytes;
    };

    struct VoxelWorldInfo
    {
        double chunk_size;
        double chunk_height;
        double chunks;
        double memory;
        double waiting;
        double jobs;
        double job_time;
        double vertex_size;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::VoxelHit>(gm::byteio::IByteWriter& _buf, const gm_structs::VoxelHit& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.type);
        gm::wire::codec::writeValue(_buf, obj.side);
        gm::wire::codec::writeValue(_buf, obj.distance);
        gm::wire::codec::writeValue(_buf, obj.hit_x);
        gm::wire::codec::writeValue(_buf, obj.hit_y);
        gm::wire::codec::writeValue(_buf, obj.hit_z);
        gm::wire::codec::writeValue(_buf, obj.next_x);
        gm::wire::codec::writeValue(_buf, obj.next_y);
        gm::wire::codec::writeValue(_buf, obj.next_z);
    }

    template<>
    inline gm_structs::VoxelHit readValue<gm_structs::VoxelHit>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::VoxelHit obj;
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.type = gm::wire::codec::readValue<double>(_buf);
        obj.side = gm::wire::codec::readValue<double>(_buf);
        obj.distance = gm::wire::codec::readValue<double>(_buf);
        obj.hit_x = gm::wire::codec::readValue<double>(_buf);
        obj.hit_y = gm::wire::codec::readValue<double>(_buf);
        obj.hit_z = gm::wire::codec::readValue<double>(_buf);
        obj.next_x = gm::wire::codec::readValue<double>(_buf);
        obj.next_y = gm::wire::codec::readValue<double>(_buf);
        obj.next_z = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::VoxelMove>(gm::byteio::IByteWriter& _buf, const gm_structs::VoxelMove& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.x);
        gm::wire::codec::writeValue(_buf, obj.y);
        gm::wire::codec::writeValue(_buf, obj.z);
        gm::wire::codec::writeValue(_buf, obj.blocked_x);
        gm::wire::codec::writeValue(_buf, obj.blocked_y);
        gm::wire::codec::writeValue(_buf, obj.blocked_z);
        gm::wire::codec::writeValue(_buf, obj.on_ground);
        gm::wire::codec::writeValue(_buf, obj.stepped);
        gm::wire::codec::writeValue(_buf, obj.ground_type);
    }

    template<>
    inline gm_structs::VoxelMove readValue<gm_structs::VoxelMove>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::VoxelMove obj;
        obj.x = gm::wire::codec::readValue<double>(_buf);
        obj.y = gm::wire::codec::readValue<double>(_buf);
        obj.z = gm::wire::codec::readValue<double>(_buf);
        obj.blocked_x = gm::wire::codec::readValue<bool>(_buf);
        obj.blocked_y = gm::wire::codec::readValue<bool>(_buf);
        obj.blocked_z = gm::wire::codec::readValue<bool>(_buf);
        obj.on_ground = gm::wire::codec::readValue<bool>(_buf);
        obj.stepped = gm::wire::codec::readValue<bool>(_buf);
        obj.ground_type = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::VoxelInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::VoxelInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.worlds);
        gm::wire::codec::writeValue(_buf, obj.data);
        gm::wire::codec::writeValue(_buf, obj.data_bytes);
    }

    template<>
    inline gm_structs::VoxelInfo readValue<gm_structs::VoxelInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::VoxelInfo obj;
        obj.threads = gm::wire::codec::readValue<double>(_buf);
        obj.worlds = gm::wire::codec::readValue<double>(_buf);
        obj.data = gm::wire::codec::readValue<double>(_buf);
        obj.data_bytes = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::VoxelWorldInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::VoxelWorldInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.chunk_size);
        gm::wire::codec::writeValue(_buf, obj.chunk_height);
        gm::wire::codec::writeValue(_buf, obj.chunks);
        gm::wire::codec::writeValue(_buf, obj.memory);
        gm::wire::codec::writeValue(_buf, obj.waiting);
        gm::wire::codec::writeValue(_buf, obj.jobs);
        gm::wire::codec::writeValue(_buf, obj.job_time);
        gm::wire::codec::writeValue(_buf, obj.vertex_size);
    }

    template<>
    inline gm_structs::VoxelWorldInfo readValue<gm_structs::VoxelWorldInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::VoxelWorldInfo obj;
        obj.chunk_size = gm::wire::codec::readValue<double>(_buf);
        obj.chunk_height = gm::wire::codec::readValue<double>(_buf);
        obj.chunks = gm::wire::codec::readValue<double>(_buf);
        obj.memory = gm::wire::codec::readValue<double>(_buf);
        obj.waiting = gm::wire::codec::readValue<double>(_buf);
        obj.jobs = gm::wire::codec::readValue<double>(_buf);
        obj.job_time = gm::wire::codec::readValue<double>(_buf);
        obj.vertex_size = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::VoxelHit>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::VoxelMove>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::VoxelInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::VoxelWorldInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

}

std::string voxel_get_version();
bool voxel_is_ready();
std::int32_t voxel_last_error_code();
std::string voxel_last_error();
std::optional<gm_structs::VoxelInfo> voxel_get_info();
std::int32_t voxel_use_threads(bool use);
void voxel_shutdown();
std::int32_t __voxel_frame();
double voxel_world_create(std::int32_t size, std::int32_t height);
std::int32_t voxel_world_destroy(double world);
std::int32_t voxel_world_clear(double world);
std::int32_t voxel_world_set_option(double world, std::int32_t option, double value);
double voxel_world_get_option(double world, std::int32_t option);
std::int32_t voxel_world_set_layout(double world, std::string_view layout);
std::string voxel_world_get_layout(double world);
std::int32_t voxel_world_on_mesh(double world, const std::optional<gm::wire::GMFunction>& callback);
double voxel_world_update(double world, double x, double y, double z);
bool voxel_world_finish(double world, double milliseconds);
std::int32_t voxel_world_remesh(double world);
std::optional<gm_structs::VoxelWorldInfo> voxel_world_get_info(double world);
std::string voxel_world_hash(double world);
std::int32_t voxel_chunk_create(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz);
bool voxel_chunk_exists(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz);
std::int32_t voxel_chunk_remove(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz);
double voxel_chunk_remove_far(double world, double x, double y, double distance);
double voxel_chunk_count(double world);
double voxel_chunk_list(double world, gm::wire::GMBuffer buffer, double offset);
double voxel_chunk_slot(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz);
double voxel_get(double world, double x, double y, double z);
std::int32_t voxel_set(double world, double x, double y, double z, double type);
double voxel_fill(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type);
double voxel_fill_sphere(double world, double x, double y, double z, double radius, double type);
double voxel_replace(double world, double x1, double y1, double z1, double x2, double y2, double z2, double from, double to);
double voxel_count(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type);
double voxel_read_box(double world, double x1, double y1, double z1, double x2, double y2, double z2, gm::wire::GMBuffer buffer, double offset, std::int32_t data_type);
double voxel_write_box(double world, double x1, double y1, double z1, double x2, double y2, double z2, gm::wire::GMBuffer buffer, double offset, std::int32_t data_type);
double voxel_fill_heights(double world, double x, double y, std::int32_t width, std::int32_t length, double bottom, gm::wire::GMBuffer buffer, double offset, std::int32_t data_type, double type);
double voxel_top(double world, double x, double y, double mask, double below);
double voxel_copy(double world, double x1, double y1, double z1, double x2, double y2, double z2);
double voxel_paste(double world, double clip, double x, double y, double z, std::int32_t turns, bool skip_air);
double voxel_clip_from_buffer(std::int32_t width, std::int32_t length, std::int32_t height, gm::wire::GMBuffer buffer, double offset, std::int32_t data_type);
double voxel_clip_get(double clip, double x, double y, double z);
double voxel_clip_size(double clip, std::int32_t axis);
double voxel_clip_pack(double clip);
double voxel_clip_unpack(gm::wire::GMBuffer buffer, double offset, double size);
std::int32_t voxel_changes_begin(double world);
double voxel_changes_end(double world);
double voxel_changes_count(double changes);
double voxel_changes_apply(double world, double changes, bool undo);
double voxel_changes_read(double changes, gm::wire::GMBuffer buffer, double offset);
double voxel_changes_pack(double changes);
double voxel_changes_unpack(gm::wire::GMBuffer buffer, double offset, double size);
double voxel_chunk_pack(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz);
double voxel_chunk_unpack(double world, gm::wire::GMBuffer buffer, double offset, double size);
std::int32_t voxel_world_pack(double world, const gm::wire::GMFunction& callback);
double voxel_world_unpack(double world, gm::wire::GMBuffer buffer, double offset, double size);
double voxel_data_size(double data);
double voxel_data_to_buffer(double data, double data_offset, double size, gm::wire::GMBuffer buffer, double offset);
std::int32_t voxel_data_destroy(double data);
std::string voxel_data_hash(double data);
double voxel_mesh_chunk(double world, std::int32_t cx, std::int32_t cy, std::int32_t cz, std::int32_t lod);
double voxel_mesh_vertices(double mesh, std::int32_t layer);
std::int32_t voxel_type_set(double world, double type, std::int32_t field, double value);
double voxel_type_get(double world, double type, std::int32_t field);
std::int32_t voxel_shape_create(double world);
std::int32_t voxel_shape_add_box(double world, std::int32_t shape, double x1, double y1, double z1, double x2, double y2, double z2);
std::int32_t voxel_shape_add_collision(double world, std::int32_t shape, double x1, double y1, double z1, double x2, double y2, double z2);
std::int32_t voxel_shape_add_cross(double world, std::int32_t shape);
std::int32_t voxel_shape_add_quad(double world, std::int32_t shape, const std::vector<double>& points, std::int32_t tile_side, std::int32_t cull_side);
std::int32_t voxel_shape_rotated(double world, std::int32_t shape, std::int32_t turns);
double voxel_get_sky_light(double world, double x, double y, double z);
double voxel_get_block_light(double world, double x, double y, double z);
double voxel_get_brightness(double world, double x, double y, double z, double sky);
std::optional<gm_structs::VoxelHit> voxel_raycast(double world, double x, double y, double z, double dx, double dy, double dz, double distance, double mask);
std::optional<gm_structs::VoxelHit> voxel_sweep_box(double world, double x, double y, double z, double width, double length, double height, double dx, double dy, double dz, double mask);
std::optional<gm_structs::VoxelMove> voxel_move_box(double world, double x, double y, double z, double width, double length, double height, double dx, double dy, double dz, double step_height, double mask);
bool voxel_box_free(double world, double x, double y, double z, double width, double length, double height, double mask);
double voxel_flood(double world, double x, double y, double z, std::int32_t mode, double mask, double distance, double limit);
bool voxel_flood_complete(double flood);
double voxel_visible(double world, const std::vector<double>& matrix, double x, double y, double z, double distance, gm::wire::GMBuffer buffer, double offset);
