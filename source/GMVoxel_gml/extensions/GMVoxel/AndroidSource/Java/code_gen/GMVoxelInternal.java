package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMVoxelBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMVoxelInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMVoxel_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMVoxel_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMVoxel_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMVoxel_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__voxel_get_version()
    {
        return __EXT_JNI__voxel_get_version();
    }
    public double __EXT_NATIVE__voxel_is_ready()
    {
        return __EXT_JNI__voxel_is_ready();
    }
    public double __EXT_NATIVE__voxel_last_error_code()
    {
        return __EXT_JNI__voxel_last_error_code();
    }
    public String __EXT_NATIVE__voxel_last_error()
    {
        return __EXT_JNI__voxel_last_error();
    }
    public double __EXT_NATIVE__voxel_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__voxel_get_info(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__voxel_use_threads(double use)
    {
        return __EXT_JNI__voxel_use_threads(use);
    }
    public double __EXT_NATIVE__voxel_shutdown()
    {
        return __EXT_JNI__voxel_shutdown();
    }
    public double __EXT_NATIVE____voxel_frame()
    {
        return __EXT_JNI____voxel_frame();
    }
    public double __EXT_NATIVE__voxel_world_create(double size, double height)
    {
        return __EXT_JNI__voxel_world_create(size, height);
    }
    public double __EXT_NATIVE__voxel_world_destroy(double world)
    {
        return __EXT_JNI__voxel_world_destroy(world);
    }
    public double __EXT_NATIVE__voxel_world_clear(double world)
    {
        return __EXT_JNI__voxel_world_clear(world);
    }
    public double __EXT_NATIVE__voxel_world_set_option(double world, double option, double value)
    {
        return __EXT_JNI__voxel_world_set_option(world, option, value);
    }
    public double __EXT_NATIVE__voxel_world_get_option(double world, double option)
    {
        return __EXT_JNI__voxel_world_get_option(world, option);
    }
    public double __EXT_NATIVE__voxel_world_set_layout(double world, String layout)
    {
        return __EXT_JNI__voxel_world_set_layout(world, layout);
    }
    public String __EXT_NATIVE__voxel_world_get_layout(double world)
    {
        return __EXT_JNI__voxel_world_get_layout(world);
    }
    public double __EXT_NATIVE__voxel_world_on_mesh(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_world_on_mesh(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_world_update(double world, double x, double y, double z)
    {
        return __EXT_JNI__voxel_world_update(world, x, y, z);
    }
    public double __EXT_NATIVE__voxel_world_finish(double world, double milliseconds)
    {
        return __EXT_JNI__voxel_world_finish(world, milliseconds);
    }
    public double __EXT_NATIVE__voxel_world_remesh(double world)
    {
        return __EXT_JNI__voxel_world_remesh(world);
    }
    public double __EXT_NATIVE__voxel_world_get_info(double world, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__voxel_world_get_info(world, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__voxel_world_hash(double world)
    {
        return __EXT_JNI__voxel_world_hash(world);
    }
    public double __EXT_NATIVE__voxel_chunk_create(double world, double cx, double cy, double cz)
    {
        return __EXT_JNI__voxel_chunk_create(world, cx, cy, cz);
    }
    public double __EXT_NATIVE__voxel_chunk_exists(double world, double cx, double cy, double cz)
    {
        return __EXT_JNI__voxel_chunk_exists(world, cx, cy, cz);
    }
    public double __EXT_NATIVE__voxel_chunk_remove(double world, double cx, double cy, double cz)
    {
        return __EXT_JNI__voxel_chunk_remove(world, cx, cy, cz);
    }
    public double __EXT_NATIVE__voxel_chunk_remove_far(double world, double x, double y, double distance)
    {
        return __EXT_JNI__voxel_chunk_remove_far(world, x, y, distance);
    }
    public double __EXT_NATIVE__voxel_chunk_count(double world)
    {
        return __EXT_JNI__voxel_chunk_count(world);
    }
    public double __EXT_NATIVE__voxel_chunk_list(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_chunk_list(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_chunk_slot(double world, double cx, double cy, double cz)
    {
        return __EXT_JNI__voxel_chunk_slot(world, cx, cy, cz);
    }
    public double __EXT_NATIVE__voxel_get(double world, double x, double y, double z)
    {
        return __EXT_JNI__voxel_get(world, x, y, z);
    }
    public double __EXT_NATIVE__voxel_set(double world, double x, double y, double z, double type)
    {
        return __EXT_JNI__voxel_set(world, x, y, z, type);
    }
    public double __EXT_NATIVE__voxel_fill(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type)
    {
        return __EXT_JNI__voxel_fill(world, x1, y1, z1, x2, y2, z2, type);
    }
    public double __EXT_NATIVE__voxel_fill_sphere(double world, double x, double y, double z, double radius, double type)
    {
        return __EXT_JNI__voxel_fill_sphere(world, x, y, z, radius, type);
    }
    public double __EXT_NATIVE__voxel_replace(double world, double x1, double y1, double z1, double x2, double y2, double z2, double from, double to)
    {
        return __EXT_JNI__voxel_replace(world, x1, y1, z1, x2, y2, z2, from, to);
    }
    public double __EXT_NATIVE__voxel_count(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type)
    {
        return __EXT_JNI__voxel_count(world, x1, y1, z1, x2, y2, z2, type);
    }
    public double __EXT_NATIVE__voxel_read_box(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_read_box(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_write_box(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_write_box(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_fill_heights(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_fill_heights(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_top(double world, double x, double y, double mask, double below)
    {
        return __EXT_JNI__voxel_top(world, x, y, mask, below);
    }
    public double __EXT_NATIVE__voxel_copy(double world, double x1, double y1, double z1, double x2, double y2, double z2)
    {
        return __EXT_JNI__voxel_copy(world, x1, y1, z1, x2, y2, z2);
    }
    public double __EXT_NATIVE__voxel_paste(double world, double clip, double x, double y, double z, double turns, double skip_air)
    {
        return __EXT_JNI__voxel_paste(world, clip, x, y, z, turns, skip_air);
    }
    public double __EXT_NATIVE__voxel_clip_from_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_clip_from_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_clip_get(double clip, double x, double y, double z)
    {
        return __EXT_JNI__voxel_clip_get(clip, x, y, z);
    }
    public double __EXT_NATIVE__voxel_clip_size(double clip, double axis)
    {
        return __EXT_JNI__voxel_clip_size(clip, axis);
    }
    public double __EXT_NATIVE__voxel_clip_pack(double clip)
    {
        return __EXT_JNI__voxel_clip_pack(clip);
    }
    public double __EXT_NATIVE__voxel_clip_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_clip_unpack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_changes_begin(double world)
    {
        return __EXT_JNI__voxel_changes_begin(world);
    }
    public double __EXT_NATIVE__voxel_changes_end(double world)
    {
        return __EXT_JNI__voxel_changes_end(world);
    }
    public double __EXT_NATIVE__voxel_changes_count(double changes)
    {
        return __EXT_JNI__voxel_changes_count(changes);
    }
    public double __EXT_NATIVE__voxel_changes_apply(double world, double changes, double undo)
    {
        return __EXT_JNI__voxel_changes_apply(world, changes, undo);
    }
    public double __EXT_NATIVE__voxel_changes_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_changes_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_changes_pack(double changes)
    {
        return __EXT_JNI__voxel_changes_pack(changes);
    }
    public double __EXT_NATIVE__voxel_changes_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_changes_unpack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_chunk_pack(double world, double cx, double cy, double cz)
    {
        return __EXT_JNI__voxel_chunk_pack(world, cx, cy, cz);
    }
    public double __EXT_NATIVE__voxel_chunk_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_chunk_unpack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_world_pack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_world_pack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_world_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_world_unpack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_data_size(double data)
    {
        return __EXT_JNI__voxel_data_size(data);
    }
    public double __EXT_NATIVE__voxel_data_to_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_data_to_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_data_destroy(double data)
    {
        return __EXT_JNI__voxel_data_destroy(data);
    }
    public String __EXT_NATIVE__voxel_data_hash(double data)
    {
        return __EXT_JNI__voxel_data_hash(data);
    }
    public double __EXT_NATIVE__voxel_mesh_chunk(double world, double cx, double cy, double cz, double lod)
    {
        return __EXT_JNI__voxel_mesh_chunk(world, cx, cy, cz, lod);
    }
    public double __EXT_NATIVE__voxel_mesh_vertices(double mesh, double layer)
    {
        return __EXT_JNI__voxel_mesh_vertices(mesh, layer);
    }
    public double __EXT_NATIVE__voxel_type_set(double world, double type, double field, double value)
    {
        return __EXT_JNI__voxel_type_set(world, type, field, value);
    }
    public double __EXT_NATIVE__voxel_type_get(double world, double type, double field)
    {
        return __EXT_JNI__voxel_type_get(world, type, field);
    }
    public double __EXT_NATIVE__voxel_shape_create(double world)
    {
        return __EXT_JNI__voxel_shape_create(world);
    }
    public double __EXT_NATIVE__voxel_shape_add_box(double world, double shape, double x1, double y1, double z1, double x2, double y2, double z2)
    {
        return __EXT_JNI__voxel_shape_add_box(world, shape, x1, y1, z1, x2, y2, z2);
    }
    public double __EXT_NATIVE__voxel_shape_add_collision(double world, double shape, double x1, double y1, double z1, double x2, double y2, double z2)
    {
        return __EXT_JNI__voxel_shape_add_collision(world, shape, x1, y1, z1, x2, y2, z2);
    }
    public double __EXT_NATIVE__voxel_shape_add_cross(double world, double shape)
    {
        return __EXT_JNI__voxel_shape_add_cross(world, shape);
    }
    public double __EXT_NATIVE__voxel_shape_add_quad(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_shape_add_quad(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__voxel_shape_rotated(double world, double shape, double turns)
    {
        return __EXT_JNI__voxel_shape_rotated(world, shape, turns);
    }
    public double __EXT_NATIVE__voxel_get_sky_light(double world, double x, double y, double z)
    {
        return __EXT_JNI__voxel_get_sky_light(world, x, y, z);
    }
    public double __EXT_NATIVE__voxel_get_block_light(double world, double x, double y, double z)
    {
        return __EXT_JNI__voxel_get_block_light(world, x, y, z);
    }
    public double __EXT_NATIVE__voxel_get_brightness(double world, double x, double y, double z, double sky)
    {
        return __EXT_JNI__voxel_get_brightness(world, x, y, z, sky);
    }
    public double __EXT_NATIVE__voxel_raycast(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__voxel_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__voxel_sweep_box(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__voxel_sweep_box(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__voxel_move_box(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__voxel_move_box(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__voxel_box_free(double world, double x, double y, double z, double width, double length, double height, double mask)
    {
        return __EXT_JNI__voxel_box_free(world, x, y, z, width, length, height, mask);
    }
    public double __EXT_NATIVE__voxel_flood(double world, double x, double y, double z, double mode, double mask, double distance, double limit)
    {
        return __EXT_JNI__voxel_flood(world, x, y, z, mode, mask, distance, limit);
    }
    public double __EXT_NATIVE__voxel_flood_complete(double flood)
    {
        return __EXT_JNI__voxel_flood_complete(flood);
    }
    public double __EXT_NATIVE__voxel_visible(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__voxel_visible(__arg_buffer, __arg_buffer_length);
    }
}