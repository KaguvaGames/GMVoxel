/**
 * @function_partial voxel_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial voxel_is_ready
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial voxel_last_error_code
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial voxel_get_info
 * @returns {Struct.VoxelInfo}
 * @function_end
 */

/**
 * @function_partial voxel_use_threads
 * @param {Bool} use
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_shutdown
 * @function_end
 */

/**
 * @function_partial __voxel_frame
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_create
 * @param {Real} size
 * @param {Real} height
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_destroy
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_clear
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_set_option
 * @param {Real} world
 * @param {Real} option
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_get_option
 * @param {Real} world
 * @param {Real} option
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_set_layout
 * @param {Real} world
 * @param {String} layout
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_get_layout
 * @param {Real} world
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial voxel_world_on_mesh
 * @param {Real} world
 * @param {Function} [callback]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_update
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_finish
 * @param {Real} world
 * @param {Real} milliseconds
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial voxel_world_remesh
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_get_info
 * @param {Real} world
 * @returns {Struct.VoxelWorldInfo}
 * @function_end
 */

/**
 * @function_partial voxel_world_hash
 * @param {Real} world
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial voxel_chunk_create
 * @param {Real} world
 * @param {Real} cx
 * @param {Real} cy
 * @param {Real} cz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_chunk_exists
 * @param {Real} world
 * @param {Real} cx
 * @param {Real} cy
 * @param {Real} cz
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial voxel_chunk_remove
 * @param {Real} world
 * @param {Real} cx
 * @param {Real} cy
 * @param {Real} cz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_chunk_remove_far
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} distance
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_chunk_count
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_chunk_list
 * @param {Real} world
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_chunk_slot
 * @param {Real} world
 * @param {Real} cx
 * @param {Real} cy
 * @param {Real} cz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_get
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_set
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_fill
 * @param {Real} world
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_fill_sphere
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} radius
 * @param {Real} type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_replace
 * @param {Real} world
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} from
 * @param {Real} to
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_count
 * @param {Real} world
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Real} type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_read_box
 * @param {Real} world
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} data_type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_write_box
 * @param {Real} world
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} data_type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_fill_heights
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} width
 * @param {Real} length
 * @param {Real} bottom
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} data_type
 * @param {Real} type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_top
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} mask
 * @param {Real} below
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_copy
 * @param {Real} world
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_paste
 * @param {Real} world
 * @param {Real} clip
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} turns
 * @param {Bool} skip_air
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_clip_from_buffer
 * @param {Real} width
 * @param {Real} length
 * @param {Real} height
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} data_type
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_clip_get
 * @param {Real} clip
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_clip_size
 * @param {Real} clip
 * @param {Real} axis
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_clip_pack
 * @param {Real} clip
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_clip_unpack
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_changes_begin
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_changes_end
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_changes_count
 * @param {Real} changes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_changes_apply
 * @param {Real} world
 * @param {Real} changes
 * @param {Bool} undo
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_changes_read
 * @param {Real} changes
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_changes_pack
 * @param {Real} changes
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_changes_unpack
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_chunk_pack
 * @param {Real} world
 * @param {Real} cx
 * @param {Real} cy
 * @param {Real} cz
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_chunk_unpack
 * @param {Real} world
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_pack
 * @param {Real} world
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_world_unpack
 * @param {Real} world
 * @param {Buffer} buffer
 * @param {Real} offset
 * @param {Real} size
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_data_size
 * @param {Real} data
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_data_to_buffer
 * @param {Real} data
 * @param {Real} data_offset
 * @param {Real} size
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_data_destroy
 * @param {Real} data
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_data_hash
 * @param {Real} data
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial voxel_mesh_chunk
 * @param {Real} world
 * @param {Real} cx
 * @param {Real} cy
 * @param {Real} cz
 * @param {Real} lod
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_mesh_vertices
 * @param {Real} mesh
 * @param {Real} layer
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_type_set
 * @param {Real} world
 * @param {Real} type
 * @param {Real} field
 * @param {Real} value
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_type_get
 * @param {Real} world
 * @param {Real} type
 * @param {Real} field
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_shape_create
 * @param {Real} world
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_shape_add_box
 * @param {Real} world
 * @param {Real} shape
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_shape_add_collision
 * @param {Real} world
 * @param {Real} shape
 * @param {Real} x1
 * @param {Real} y1
 * @param {Real} z1
 * @param {Real} x2
 * @param {Real} y2
 * @param {Real} z2
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_shape_add_cross
 * @param {Real} world
 * @param {Real} shape
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_shape_add_quad
 * @param {Real} world
 * @param {Real} shape
 * @param {Array[Real]} points
 * @param {Real} tile_side
 * @param {Real} cull_side
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_shape_rotated
 * @param {Real} world
 * @param {Real} shape
 * @param {Real} turns
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_get_sky_light
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_get_block_light
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_get_brightness
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} sky
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_raycast
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} dx
 * @param {Real} dy
 * @param {Real} dz
 * @param {Real} distance
 * @param {Real} mask
 * @returns {Struct.VoxelHit}
 * @function_end
 */

/**
 * @function_partial voxel_sweep_box
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} width
 * @param {Real} length
 * @param {Real} height
 * @param {Real} dx
 * @param {Real} dy
 * @param {Real} dz
 * @param {Real} mask
 * @returns {Struct.VoxelHit}
 * @function_end
 */

/**
 * @function_partial voxel_move_box
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} width
 * @param {Real} length
 * @param {Real} height
 * @param {Real} dx
 * @param {Real} dy
 * @param {Real} dz
 * @param {Real} step_height
 * @param {Real} mask
 * @returns {Struct.VoxelMove}
 * @function_end
 */

/**
 * @function_partial voxel_box_free
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} width
 * @param {Real} length
 * @param {Real} height
 * @param {Real} mask
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial voxel_flood
 * @param {Real} world
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} mode
 * @param {Real} mask
 * @param {Real} distance
 * @param {Real} limit
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial voxel_flood_complete
 * @param {Real} flood
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial voxel_visible
 * @param {Real} world
 * @param {Array[Real]} matrix
 * @param {Real} x
 * @param {Real} y
 * @param {Real} z
 * @param {Real} distance
 * @param {Buffer} buffer
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial VoxelHit
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @member {Real} type
 * @member {Real} side
 * @member {Real} distance
 * @member {Real} hit_x
 * @member {Real} hit_y
 * @member {Real} hit_z
 * @member {Real} next_x
 * @member {Real} next_y
 * @member {Real} next_z
 * @struct_end
 */

/**
 * @struct_partial VoxelMove
 * @member {Real} x
 * @member {Real} y
 * @member {Real} z
 * @member {Bool} blocked_x
 * @member {Bool} blocked_y
 * @member {Bool} blocked_z
 * @member {Bool} on_ground
 * @member {Bool} stepped
 * @member {Real} ground_type
 * @struct_end
 */

/**
 * @struct_partial VoxelInfo
 * @member {Real} threads
 * @member {Real} worlds
 * @member {Real} data
 * @member {Real} data_bytes
 * @struct_end
 */

/**
 * @struct_partial VoxelWorldInfo
 * @member {Real} chunk_size
 * @member {Real} chunk_height
 * @member {Real} chunks
 * @member {Real} memory
 * @member {Real} waiting
 * @member {Real} jobs
 * @member {Real} job_time
 * @member {Real} vertex_size
 * @struct_end
 */

/**
 * @enum_partial VoxelError
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member OutOfMemory
 * @member OutOfRange
 * @member NoChunk
 * @member BadData
 * @member BufferTooSmall
 * @member Busy
 * @member WrongKind
 * @enum_end
 */

/**
 * @enum_partial VoxelOption
 * @member Greedy
 * @member CornerShade
 * @member SmoothLight
 * @member Lighting
 * @member SkyLight
 * @member OpenSides
 * @member OpenBottom
 * @member WaitNeighbours
 * @member ViewDistance
 * @member Lod1
 * @member Lod2
 * @member Lod3
 * @member RightHanded
 * @member AtlasColumns
 * @member AtlasRows
 * @member AtlasInset
 * @member MinLight
 * @member SideShade
 * @member FrameBudget
 * @enum_end
 */

/**
 * @enum_partial VoxelTypeField
 * @member Render
 * @member Shape
 * @member TileRight
 * @member TileLeft
 * @member TileFront
 * @member TileBack
 * @member TileTop
 * @member TileBottom
 * @member Mask
 * @member Filter
 * @member Light
 * @member CullSame
 * @member CornerShade
 * @member Extra
 * @member Color
 * @member Alpha
 * @member Drop
 * @enum_end
 */

/**
 * @enum_partial VoxelRender
 * @member None
 * @member Opaque
 * @member Cutout
 * @member Transparent
 * @enum_end
 */

/**
 * @enum_partial VoxelFlood
 * @member SameType
 * @member Matching
 * @member NotMatching
 * @enum_end
 */

