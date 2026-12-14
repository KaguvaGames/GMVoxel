{
  "$GMExtension": "",
  "%Name": "GMVoxel",
  "androidactivityinject": null,
  "androidclassname": "GMVoxel",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMVoxel",
  "copyToTargets": -1,
  "description": "Native worker pool",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMVoxel.ext",
      "final": "voxel_shutdown",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_get_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__voxel_get_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_get_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_is_ready",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_is_ready",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_is_ready",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_last_error_code",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_last_error_code",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_last_error_code",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_last_error",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE__voxel_last_error",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_last_error",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_get_info",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_use_threads",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} use\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_use_threads",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_use_threads",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_shutdown",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_shutdown",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_shutdown",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_frame",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE____voxel_frame",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__voxel_frame",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_world_create",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} size\n@param {Real} height\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_world_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_world_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_world_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_world_clear",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_clear",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_world_clear",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_world_set_option",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} option\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_set_option",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_world_set_option",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_world_get_option",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} option\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_get_option",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_world_get_option",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_world_set_layout",
          "argCount": 2,
          "args": [
            2,
            1
          ],
          "documentation": "@param {Real} world\n@param {String} layout\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_set_layout",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_world_set_layout",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_world_get_layout",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {String}",
          "externalName": "__EXT_NATIVE__voxel_world_get_layout",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_world_get_layout",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_world_on_mesh",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_on_mesh",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_world_on_mesh",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_world_update",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_update",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_world_update",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_world_finish",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} milliseconds\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_finish",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_world_finish",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_world_remesh",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_remesh",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_world_remesh",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_world_get_info",
          "argCount": 3,
          "args": [
            2,
            1,
            2
          ],
          "documentation": "@param {Real} world\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_get_info",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_world_get_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_world_hash",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {String}",
          "externalName": "__EXT_NATIVE__voxel_world_hash",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_world_hash",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_chunk_create",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} cx\n@param {Real} cy\n@param {Real} cz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_chunk_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_chunk_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_chunk_exists",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} cx\n@param {Real} cy\n@param {Real} cz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_chunk_exists",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_chunk_exists",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_chunk_remove",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} cx\n@param {Real} cy\n@param {Real} cz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_chunk_remove",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_chunk_remove",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_chunk_remove_far",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} distance\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_chunk_remove_far",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_chunk_remove_far",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_chunk_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_chunk_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_chunk_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_chunk_list",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_chunk_list",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_chunk_list",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_chunk_slot",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} cx\n@param {Real} cy\n@param {Real} cz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_chunk_slot",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_chunk_slot",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_get",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_set",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} type\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_fill",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@param {Real} type\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_fill",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_fill",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_fill_sphere",
          "argCount": 6,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} radius\n@param {Real} type\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_fill_sphere",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_fill_sphere",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_replace",
          "argCount": 9,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@param {Real} from\n@param {Real} to\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_replace",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_replace",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_count",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@param {Real} type\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_read_box",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_read_box",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_read_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_write_box",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_write_box",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_write_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_fill_heights",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_fill_heights",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_fill_heights",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_top",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} mask\n@param {Real} below\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_top",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_top",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_copy",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_copy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_copy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_paste",
          "argCount": 7,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} clip\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} turns\n@param {Real} skip_air\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_paste",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_paste",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_clip_from_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_clip_from_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_clip_from_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_clip_get",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} clip\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_clip_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_clip_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_clip_size",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} clip\n@param {Real} axis\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_clip_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_clip_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_clip_pack",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} clip\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_clip_pack",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_clip_pack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_clip_unpack",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_clip_unpack",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_clip_unpack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_changes_begin",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_changes_begin",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_changes_begin",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_changes_end",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_changes_end",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_changes_end",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_changes_count",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} changes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_changes_count",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_changes_count",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_changes_apply",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} changes\n@param {Real} undo\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_changes_apply",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_changes_apply",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_changes_read",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_changes_read",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_changes_read",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_changes_pack",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} changes\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_changes_pack",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_changes_pack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_changes_unpack",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_changes_unpack",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_changes_unpack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_chunk_pack",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} cx\n@param {Real} cy\n@param {Real} cz\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_chunk_pack",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_chunk_pack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_chunk_unpack",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_chunk_unpack",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_chunk_unpack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_world_pack",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_pack",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_world_pack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_world_unpack",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_world_unpack",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_world_unpack",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_data_size",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} data\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_data_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_data_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_data_to_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_data_to_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_data_to_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_data_destroy",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} data\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_data_destroy",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_data_destroy",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_data_hash",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} data\n@returns {String}",
          "externalName": "__EXT_NATIVE__voxel_data_hash",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_data_hash",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_mesh_chunk",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} cx\n@param {Real} cy\n@param {Real} cz\n@param {Real} lod\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_mesh_chunk",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_mesh_chunk",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_mesh_vertices",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} mesh\n@param {Real} layer\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_mesh_vertices",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_mesh_vertices",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_type_set",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} type\n@param {Real} field\n@param {Real} value\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_type_set",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_type_set",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_type_get",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} type\n@param {Real} field\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_type_get",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_type_get",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_shape_create",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} world\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_shape_create",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_shape_create",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_shape_add_box",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} shape\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_shape_add_box",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_shape_add_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_shape_add_collision",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} shape\n@param {Real} x1\n@param {Real} y1\n@param {Real} z1\n@param {Real} x2\n@param {Real} y2\n@param {Real} z2\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_shape_add_collision",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_shape_add_collision",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_shape_add_cross",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} shape\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_shape_add_cross",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_shape_add_cross",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_shape_add_quad",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_shape_add_quad",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_shape_add_quad",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_shape_rotated",
          "argCount": 3,
          "args": [
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} shape\n@param {Real} turns\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_shape_rotated",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_shape_rotated",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_get_sky_light",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_get_sky_light",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_get_sky_light",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_get_block_light",
          "argCount": 4,
          "args": [
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_get_block_light",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_get_block_light",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_get_brightness",
          "argCount": 5,
          "args": [
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} sky\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_get_brightness",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_get_brightness",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_raycast",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_raycast",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_raycast",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_sweep_box",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_sweep_box",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_sweep_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_move_box",
          "argCount": 4,
          "args": [
            1,
            2,
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@param {Pointer} _ret_buffer\n@param {Real} _ret_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_move_box",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_move_box",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_box_free",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} width\n@param {Real} length\n@param {Real} height\n@param {Real} mask\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_box_free",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_box_free",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_flood",
          "argCount": 8,
          "args": [
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2
          ],
          "documentation": "@param {Real} world\n@param {Real} x\n@param {Real} y\n@param {Real} z\n@param {Real} mode\n@param {Real} mask\n@param {Real} distance\n@param {Real} limit\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_flood",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_flood",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "voxel_flood_complete",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} flood\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_flood_complete",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "voxel_flood_complete",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__voxel_visible",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\n@param {Real} _arg_buffer_length\n@returns {Real}",
          "externalName": "__EXT_NATIVE__voxel_visible",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__voxel_visible",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMVoxel_invocation_handler",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMVoxel_invocation_handler",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMVoxel_invocation_handler",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMVoxel_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMVoxel_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMVoxel_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMVoxel.js",
          "name": "GMVoxel.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMVoxel.dll",
          "name": "GMVoxel.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMVoxel.dylib",
          "name": "libGMVoxel.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMVoxel.so",
          "name": "libGMVoxel.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMVoxel.xcframework",
      "embed": 0,
      "name": "GMVoxel.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Zlib",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMVoxel",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMVoxel",
    "path": "folders/GMVoxel.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}