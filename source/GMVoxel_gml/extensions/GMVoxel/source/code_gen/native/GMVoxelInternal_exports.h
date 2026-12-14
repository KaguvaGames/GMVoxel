// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMVoxel_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMVoxel_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__voxel_get_version();
GMEXPORT double __EXT_NATIVE__voxel_is_ready();
GMEXPORT double __EXT_NATIVE__voxel_last_error_code();
GMEXPORT char* __EXT_NATIVE__voxel_last_error();
GMEXPORT double __EXT_NATIVE__voxel_get_info(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_use_threads(double use);
GMEXPORT double __EXT_NATIVE__voxel_shutdown();
GMEXPORT double __EXT_NATIVE____voxel_frame();
GMEXPORT double __EXT_NATIVE__voxel_world_create(double size, double height);
GMEXPORT double __EXT_NATIVE__voxel_world_destroy(double world);
GMEXPORT double __EXT_NATIVE__voxel_world_clear(double world);
GMEXPORT double __EXT_NATIVE__voxel_world_set_option(double world, double option, double value);
GMEXPORT double __EXT_NATIVE__voxel_world_get_option(double world, double option);
GMEXPORT double __EXT_NATIVE__voxel_world_set_layout(double world, char* layout);
GMEXPORT char* __EXT_NATIVE__voxel_world_get_layout(double world);
GMEXPORT double __EXT_NATIVE__voxel_world_on_mesh(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_world_update(double world, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__voxel_world_finish(double world, double milliseconds);
GMEXPORT double __EXT_NATIVE__voxel_world_remesh(double world);
GMEXPORT double __EXT_NATIVE__voxel_world_get_info(double world, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__voxel_world_hash(double world);
GMEXPORT double __EXT_NATIVE__voxel_chunk_create(double world, double cx, double cy, double cz);
GMEXPORT double __EXT_NATIVE__voxel_chunk_exists(double world, double cx, double cy, double cz);
GMEXPORT double __EXT_NATIVE__voxel_chunk_remove(double world, double cx, double cy, double cz);
GMEXPORT double __EXT_NATIVE__voxel_chunk_remove_far(double world, double x, double y, double distance);
GMEXPORT double __EXT_NATIVE__voxel_chunk_count(double world);
GMEXPORT double __EXT_NATIVE__voxel_chunk_list(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_chunk_slot(double world, double cx, double cy, double cz);
GMEXPORT double __EXT_NATIVE__voxel_get(double world, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__voxel_set(double world, double x, double y, double z, double type);
GMEXPORT double __EXT_NATIVE__voxel_fill(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type);
GMEXPORT double __EXT_NATIVE__voxel_fill_sphere(double world, double x, double y, double z, double radius, double type);
GMEXPORT double __EXT_NATIVE__voxel_replace(double world, double x1, double y1, double z1, double x2, double y2, double z2, double from, double to);
GMEXPORT double __EXT_NATIVE__voxel_count(double world, double x1, double y1, double z1, double x2, double y2, double z2, double type);
GMEXPORT double __EXT_NATIVE__voxel_read_box(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_write_box(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_fill_heights(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_top(double world, double x, double y, double mask, double below);
GMEXPORT double __EXT_NATIVE__voxel_copy(double world, double x1, double y1, double z1, double x2, double y2, double z2);
GMEXPORT double __EXT_NATIVE__voxel_paste(double world, double clip, double x, double y, double z, double turns, double skip_air);
GMEXPORT double __EXT_NATIVE__voxel_clip_from_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_clip_get(double clip, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__voxel_clip_size(double clip, double axis);
GMEXPORT double __EXT_NATIVE__voxel_clip_pack(double clip);
GMEXPORT double __EXT_NATIVE__voxel_clip_unpack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_changes_begin(double world);
GMEXPORT double __EXT_NATIVE__voxel_changes_end(double world);
GMEXPORT double __EXT_NATIVE__voxel_changes_count(double changes);
GMEXPORT double __EXT_NATIVE__voxel_changes_apply(double world, double changes, double undo);
GMEXPORT double __EXT_NATIVE__voxel_changes_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_changes_pack(double changes);
GMEXPORT double __EXT_NATIVE__voxel_changes_unpack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_chunk_pack(double world, double cx, double cy, double cz);
GMEXPORT double __EXT_NATIVE__voxel_chunk_unpack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_world_pack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_world_unpack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_data_size(double data);
GMEXPORT double __EXT_NATIVE__voxel_data_to_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_data_destroy(double data);
GMEXPORT char* __EXT_NATIVE__voxel_data_hash(double data);
GMEXPORT double __EXT_NATIVE__voxel_mesh_chunk(double world, double cx, double cy, double cz, double lod);
GMEXPORT double __EXT_NATIVE__voxel_mesh_vertices(double mesh, double layer);
GMEXPORT double __EXT_NATIVE__voxel_type_set(double world, double type, double field, double value);
GMEXPORT double __EXT_NATIVE__voxel_type_get(double world, double type, double field);
GMEXPORT double __EXT_NATIVE__voxel_shape_create(double world);
GMEXPORT double __EXT_NATIVE__voxel_shape_add_box(double world, double shape, double x1, double y1, double z1, double x2, double y2, double z2);
GMEXPORT double __EXT_NATIVE__voxel_shape_add_collision(double world, double shape, double x1, double y1, double z1, double x2, double y2, double z2);
GMEXPORT double __EXT_NATIVE__voxel_shape_add_cross(double world, double shape);
GMEXPORT double __EXT_NATIVE__voxel_shape_add_quad(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_shape_rotated(double world, double shape, double turns);
GMEXPORT double __EXT_NATIVE__voxel_get_sky_light(double world, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__voxel_get_block_light(double world, double x, double y, double z);
GMEXPORT double __EXT_NATIVE__voxel_get_brightness(double world, double x, double y, double z, double sky);
GMEXPORT double __EXT_NATIVE__voxel_raycast(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_sweep_box(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_move_box(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__voxel_box_free(double world, double x, double y, double z, double width, double length, double height, double mask);
GMEXPORT double __EXT_NATIVE__voxel_flood(double world, double x, double y, double z, double mode, double mask, double distance, double limit);
GMEXPORT double __EXT_NATIVE__voxel_flood_complete(double flood);
GMEXPORT double __EXT_NATIVE__voxel_visible(char* __arg_buffer, double __arg_buffer_length);

