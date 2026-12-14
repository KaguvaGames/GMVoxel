// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMVoxelInternal_ios.h"
#import "native/GMVoxelInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMVoxelInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMVoxelInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__voxel_get_version
{
    return __EXT_NATIVE__voxel_get_version();
}
- (double)__EXT_NATIVE__voxel_is_ready
{
    return __EXT_NATIVE__voxel_is_ready();
}
- (double)__EXT_NATIVE__voxel_last_error_code
{
    return __EXT_NATIVE__voxel_last_error_code();
}
- (char*)__EXT_NATIVE__voxel_last_error
{
    return __EXT_NATIVE__voxel_last_error();
}
- (double)__EXT_NATIVE__voxel_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__voxel_get_info(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__voxel_use_threads:(double)use
{
    return __EXT_NATIVE__voxel_use_threads(use);
}
- (double)__EXT_NATIVE__voxel_shutdown
{
    return __EXT_NATIVE__voxel_shutdown();
}
- (double)__EXT_NATIVE____voxel_frame
{
    return __EXT_NATIVE____voxel_frame();
}
- (double)__EXT_NATIVE__voxel_world_create:(double)size arg1:(double)height
{
    return __EXT_NATIVE__voxel_world_create(size, height);
}
- (double)__EXT_NATIVE__voxel_world_destroy:(double)world
{
    return __EXT_NATIVE__voxel_world_destroy(world);
}
- (double)__EXT_NATIVE__voxel_world_clear:(double)world
{
    return __EXT_NATIVE__voxel_world_clear(world);
}
- (double)__EXT_NATIVE__voxel_world_set_option:(double)world arg1:(double)option arg2:(double)value
{
    return __EXT_NATIVE__voxel_world_set_option(world, option, value);
}
- (double)__EXT_NATIVE__voxel_world_get_option:(double)world arg1:(double)option
{
    return __EXT_NATIVE__voxel_world_get_option(world, option);
}
- (double)__EXT_NATIVE__voxel_world_set_layout:(double)world arg1:(char*)layout
{
    return __EXT_NATIVE__voxel_world_set_layout(world, layout);
}
- (char*)__EXT_NATIVE__voxel_world_get_layout:(double)world
{
    return __EXT_NATIVE__voxel_world_get_layout(world);
}
- (double)__EXT_NATIVE__voxel_world_on_mesh:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_world_on_mesh(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_world_update:(double)world arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__voxel_world_update(world, x, y, z);
}
- (double)__EXT_NATIVE__voxel_world_finish:(double)world arg1:(double)milliseconds
{
    return __EXT_NATIVE__voxel_world_finish(world, milliseconds);
}
- (double)__EXT_NATIVE__voxel_world_remesh:(double)world
{
    return __EXT_NATIVE__voxel_world_remesh(world);
}
- (double)__EXT_NATIVE__voxel_world_get_info:(double)world arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__voxel_world_get_info(world, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__voxel_world_hash:(double)world
{
    return __EXT_NATIVE__voxel_world_hash(world);
}
- (double)__EXT_NATIVE__voxel_chunk_create:(double)world arg1:(double)cx arg2:(double)cy arg3:(double)cz
{
    return __EXT_NATIVE__voxel_chunk_create(world, cx, cy, cz);
}
- (double)__EXT_NATIVE__voxel_chunk_exists:(double)world arg1:(double)cx arg2:(double)cy arg3:(double)cz
{
    return __EXT_NATIVE__voxel_chunk_exists(world, cx, cy, cz);
}
- (double)__EXT_NATIVE__voxel_chunk_remove:(double)world arg1:(double)cx arg2:(double)cy arg3:(double)cz
{
    return __EXT_NATIVE__voxel_chunk_remove(world, cx, cy, cz);
}
- (double)__EXT_NATIVE__voxel_chunk_remove_far:(double)world arg1:(double)x arg2:(double)y arg3:(double)distance
{
    return __EXT_NATIVE__voxel_chunk_remove_far(world, x, y, distance);
}
- (double)__EXT_NATIVE__voxel_chunk_count:(double)world
{
    return __EXT_NATIVE__voxel_chunk_count(world);
}
- (double)__EXT_NATIVE__voxel_chunk_list:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_chunk_list(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_chunk_slot:(double)world arg1:(double)cx arg2:(double)cy arg3:(double)cz
{
    return __EXT_NATIVE__voxel_chunk_slot(world, cx, cy, cz);
}
- (double)__EXT_NATIVE__voxel_get:(double)world arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__voxel_get(world, x, y, z);
}
- (double)__EXT_NATIVE__voxel_set:(double)world arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)type
{
    return __EXT_NATIVE__voxel_set(world, x, y, z, type);
}
- (double)__EXT_NATIVE__voxel_fill:(double)world arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2 arg7:(double)type
{
    return __EXT_NATIVE__voxel_fill(world, x1, y1, z1, x2, y2, z2, type);
}
- (double)__EXT_NATIVE__voxel_fill_sphere:(double)world arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)radius arg5:(double)type
{
    return __EXT_NATIVE__voxel_fill_sphere(world, x, y, z, radius, type);
}
- (double)__EXT_NATIVE__voxel_replace:(double)world arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2 arg7:(double)from arg8:(double)to
{
    return __EXT_NATIVE__voxel_replace(world, x1, y1, z1, x2, y2, z2, from, to);
}
- (double)__EXT_NATIVE__voxel_count:(double)world arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2 arg7:(double)type
{
    return __EXT_NATIVE__voxel_count(world, x1, y1, z1, x2, y2, z2, type);
}
- (double)__EXT_NATIVE__voxel_read_box:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_read_box(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_write_box:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_write_box(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_fill_heights:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_fill_heights(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_top:(double)world arg1:(double)x arg2:(double)y arg3:(double)mask arg4:(double)below
{
    return __EXT_NATIVE__voxel_top(world, x, y, mask, below);
}
- (double)__EXT_NATIVE__voxel_copy:(double)world arg1:(double)x1 arg2:(double)y1 arg3:(double)z1 arg4:(double)x2 arg5:(double)y2 arg6:(double)z2
{
    return __EXT_NATIVE__voxel_copy(world, x1, y1, z1, x2, y2, z2);
}
- (double)__EXT_NATIVE__voxel_paste:(double)world arg1:(double)clip arg2:(double)x arg3:(double)y arg4:(double)z arg5:(double)turns arg6:(double)skip_air
{
    return __EXT_NATIVE__voxel_paste(world, clip, x, y, z, turns, skip_air);
}
- (double)__EXT_NATIVE__voxel_clip_from_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_clip_from_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_clip_get:(double)clip arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__voxel_clip_get(clip, x, y, z);
}
- (double)__EXT_NATIVE__voxel_clip_size:(double)clip arg1:(double)axis
{
    return __EXT_NATIVE__voxel_clip_size(clip, axis);
}
- (double)__EXT_NATIVE__voxel_clip_pack:(double)clip
{
    return __EXT_NATIVE__voxel_clip_pack(clip);
}
- (double)__EXT_NATIVE__voxel_clip_unpack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_clip_unpack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_changes_begin:(double)world
{
    return __EXT_NATIVE__voxel_changes_begin(world);
}
- (double)__EXT_NATIVE__voxel_changes_end:(double)world
{
    return __EXT_NATIVE__voxel_changes_end(world);
}
- (double)__EXT_NATIVE__voxel_changes_count:(double)changes
{
    return __EXT_NATIVE__voxel_changes_count(changes);
}
- (double)__EXT_NATIVE__voxel_changes_apply:(double)world arg1:(double)changes arg2:(double)undo
{
    return __EXT_NATIVE__voxel_changes_apply(world, changes, undo);
}
- (double)__EXT_NATIVE__voxel_changes_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_changes_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_changes_pack:(double)changes
{
    return __EXT_NATIVE__voxel_changes_pack(changes);
}
- (double)__EXT_NATIVE__voxel_changes_unpack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_changes_unpack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_chunk_pack:(double)world arg1:(double)cx arg2:(double)cy arg3:(double)cz
{
    return __EXT_NATIVE__voxel_chunk_pack(world, cx, cy, cz);
}
- (double)__EXT_NATIVE__voxel_chunk_unpack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_chunk_unpack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_world_pack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_world_pack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_world_unpack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_world_unpack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_data_size:(double)data
{
    return __EXT_NATIVE__voxel_data_size(data);
}
- (double)__EXT_NATIVE__voxel_data_to_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_data_to_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_data_destroy:(double)data
{
    return __EXT_NATIVE__voxel_data_destroy(data);
}
- (char*)__EXT_NATIVE__voxel_data_hash:(double)data
{
    return __EXT_NATIVE__voxel_data_hash(data);
}
- (double)__EXT_NATIVE__voxel_mesh_chunk:(double)world arg1:(double)cx arg2:(double)cy arg3:(double)cz arg4:(double)lod
{
    return __EXT_NATIVE__voxel_mesh_chunk(world, cx, cy, cz, lod);
}
- (double)__EXT_NATIVE__voxel_mesh_vertices:(double)mesh arg1:(double)layer
{
    return __EXT_NATIVE__voxel_mesh_vertices(mesh, layer);
}
- (double)__EXT_NATIVE__voxel_type_set:(double)world arg1:(double)type arg2:(double)field arg3:(double)value
{
    return __EXT_NATIVE__voxel_type_set(world, type, field, value);
}
- (double)__EXT_NATIVE__voxel_type_get:(double)world arg1:(double)type arg2:(double)field
{
    return __EXT_NATIVE__voxel_type_get(world, type, field);
}
- (double)__EXT_NATIVE__voxel_shape_create:(double)world
{
    return __EXT_NATIVE__voxel_shape_create(world);
}
- (double)__EXT_NATIVE__voxel_shape_add_box:(double)world arg1:(double)shape arg2:(double)x1 arg3:(double)y1 arg4:(double)z1 arg5:(double)x2 arg6:(double)y2 arg7:(double)z2
{
    return __EXT_NATIVE__voxel_shape_add_box(world, shape, x1, y1, z1, x2, y2, z2);
}
- (double)__EXT_NATIVE__voxel_shape_add_collision:(double)world arg1:(double)shape arg2:(double)x1 arg3:(double)y1 arg4:(double)z1 arg5:(double)x2 arg6:(double)y2 arg7:(double)z2
{
    return __EXT_NATIVE__voxel_shape_add_collision(world, shape, x1, y1, z1, x2, y2, z2);
}
- (double)__EXT_NATIVE__voxel_shape_add_cross:(double)world arg1:(double)shape
{
    return __EXT_NATIVE__voxel_shape_add_cross(world, shape);
}
- (double)__EXT_NATIVE__voxel_shape_add_quad:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_shape_add_quad(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__voxel_shape_rotated:(double)world arg1:(double)shape arg2:(double)turns
{
    return __EXT_NATIVE__voxel_shape_rotated(world, shape, turns);
}
- (double)__EXT_NATIVE__voxel_get_sky_light:(double)world arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__voxel_get_sky_light(world, x, y, z);
}
- (double)__EXT_NATIVE__voxel_get_block_light:(double)world arg1:(double)x arg2:(double)y arg3:(double)z
{
    return __EXT_NATIVE__voxel_get_block_light(world, x, y, z);
}
- (double)__EXT_NATIVE__voxel_get_brightness:(double)world arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)sky
{
    return __EXT_NATIVE__voxel_get_brightness(world, x, y, z, sky);
}
- (double)__EXT_NATIVE__voxel_raycast:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__voxel_raycast(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__voxel_sweep_box:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__voxel_sweep_box(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__voxel_move_box:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__voxel_move_box(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__voxel_box_free:(double)world arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)width arg5:(double)length arg6:(double)height arg7:(double)mask
{
    return __EXT_NATIVE__voxel_box_free(world, x, y, z, width, length, height, mask);
}
- (double)__EXT_NATIVE__voxel_flood:(double)world arg1:(double)x arg2:(double)y arg3:(double)z arg4:(double)mode arg5:(double)mask arg6:(double)distance arg7:(double)limit
{
    return __EXT_NATIVE__voxel_flood(world, x, y, z, mode, mask, distance, limit);
}
- (double)__EXT_NATIVE__voxel_flood_complete:(double)flood
{
    return __EXT_NATIVE__voxel_flood_complete(flood);
}
- (double)__EXT_NATIVE__voxel_visible:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__voxel_visible(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMVoxel_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMVoxel_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMVoxel_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMVoxel_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

