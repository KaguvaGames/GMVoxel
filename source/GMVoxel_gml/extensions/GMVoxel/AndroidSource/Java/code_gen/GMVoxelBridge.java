package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMVoxelBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMVoxel");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMVoxel_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMVoxel_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__voxel_get_version();
    public static native double __EXT_JNI__voxel_is_ready();
    public static native double __EXT_JNI__voxel_last_error_code();
    public static native String __EXT_JNI__voxel_last_error();
    public static native double __EXT_JNI__voxel_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__voxel_use_threads(double use);
    public static native double __EXT_JNI__voxel_shutdown();
    public static native double __EXT_JNI____voxel_frame();
    public static native double __EXT_JNI__voxel_world_create(double size, double height);
    public static native double __EXT_JNI__voxel_world_destroy(double world);
    public static native double __EXT_JNI__voxel_world_clear(double world);
    public static native double __EXT_JNI__voxel_world_set_option(double world, double option, double value);
    public static native double __EXT_JNI__voxel_world_get_option(double world, double option);
    public static native double __EXT_JNI__voxel_world_set_layout(double world, String layout);
    public static native String __EXT_JNI__voxel_world_get_layout(double world);
    public static native double __EXT_JNI__voxel_world_on_mesh(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_world_update(double world, double x, double y, double z);
    public static native double __EXT_JNI__voxel_world_finish(double world, double milliseconds);
    public static native double __EXT_JNI__voxel_world_remesh(double world);
    public static native double __EXT_JNI__voxel_world_get_info(double world, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__voxel_world_hash(double world);
    public static native double __EXT_JNI__voxel_chunk_create(double world, double cx, double cy, double cz);
    public static native double __EXT_JNI__voxel_chunk_exists(double world, double cx, double cy, double cz);
    public static native double __EXT_JNI__voxel_chunk_remove(double world, double cx, double cy, double cz);
    public static native double __EXT_JNI__voxel_chunk_remove_far(double world, double x, double y, double distance);
    public static native double __EXT_JNI__voxel_chunk_count(double world);
    public static native double __EXT_JNI__voxel_chunk_list(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_chunk_slot(double world, double cx, double cy, double cz);
    public static native double __EXT_JNI__voxel_get(double world, double x, double y, double z);
    public static native double __EXT_JNI__voxel_set(double world, double x, double y, double z, double type);
    public static native double __EXT_JNI__voxel_fill(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type);
    public static native double __EXT_JNI__voxel_fill_sphere(double world, double x, double y, double z, double radius, double type);
    public static native double __EXT_JNI__voxel_replace(double world, double x1, double y1, double z1, double x2, double y2, double z2, double from, double to);
    public static native double __EXT_JNI__voxel_count(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type);
    public static native double __EXT_JNI__voxel_read_box(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_write_box(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_fill_heights(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_top(double world, double x, double y, double mask, double below);
    public static native double __EXT_JNI__voxel_copy(double world, double x1, double y1, double z1, double x2, double y2, double z2);
    public static native double __EXT_JNI__voxel_paste(double world, double clip, double x, double y, double z, double turns, double skip_air);
    public static native double __EXT_JNI__voxel_clip_from_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_clip_get(double clip, double x, double y, double z);
    public static native double __EXT_JNI__voxel_clip_size(double clip, double axis);
    public static native double __EXT_JNI__voxel_clip_pack(double clip);
    public static native double __EXT_JNI__voxel_clip_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_changes_begin(double world);
    public static native double __EXT_JNI__voxel_changes_end(double world);
    public static native double __EXT_JNI__voxel_changes_count(double changes);
    public static native double __EXT_JNI__voxel_changes_apply(double world, double changes, double undo);
    public static native double __EXT_JNI__voxel_changes_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_changes_pack(double changes);
    public static native double __EXT_JNI__voxel_changes_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_chunk_pack(double world, double cx, double cy, double cz);
    public static native double __EXT_JNI__voxel_chunk_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_world_pack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_world_unpack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_data_size(double data);
    public static native double __EXT_JNI__voxel_data_to_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_data_destroy(double data);
    public static native String __EXT_JNI__voxel_data_hash(double data);
    public static native double __EXT_JNI__voxel_mesh_chunk(double world, double cx, double cy, double cz, double lod);
    public static native double __EXT_JNI__voxel_mesh_vertices(double mesh, double layer);
    public static native double __EXT_JNI__voxel_type_set(double world, double type, double field, double value);
    public static native double __EXT_JNI__voxel_type_get(double world, double type, double field);
    public static native double __EXT_JNI__voxel_shape_create(double world);
    public static native double __EXT_JNI__voxel_shape_add_box(double world, double shape, double x1, double y1, double z1, double x2, double y2, double z2);
    public static native double __EXT_JNI__voxel_shape_add_collision(double world, double shape, double x1, double y1, double z1, double x2, double y2, double z2);
    public static native double __EXT_JNI__voxel_shape_add_cross(double world, double shape);
    public static native double __EXT_JNI__voxel_shape_add_quad(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__voxel_shape_rotated(double world, double shape, double turns);
    public static native double __EXT_JNI__voxel_get_sky_light(double world, double x, double y, double z);
    public static native double __EXT_JNI__voxel_get_block_light(double world, double x, double y, double z);
    public static native double __EXT_JNI__voxel_get_brightness(double world, double x, double y, double z, double sky);
    public static native double __EXT_JNI__voxel_raycast(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__voxel_sweep_box(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__voxel_move_box(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__voxel_box_free(double world, double x, double y, double z, double width, double length, double height, double mask);
    public static native double __EXT_JNI__voxel_flood(double world, double x, double y, double z, double mode, double mask, double distance, double limit);
    public static native double __EXT_JNI__voxel_flood_complete(double flood);
    public static native double __EXT_JNI__voxel_visible(ByteBuffer __arg_buffer, double __arg_buffer_length);
}