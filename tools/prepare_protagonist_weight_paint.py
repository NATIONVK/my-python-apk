"""Prepare an interactive Blender Weight Paint session for the protagonist.

Run this from Blender's Text Editor after opening HP_Protagonist_Source.blend.
It does not paint weights automatically. It selects the welded skin and enables
normalized, mirrored painting so an artist can refine each deformation zone.
"""
import bpy

BODY_NAME = "HP_Welded_Deformable_Body"
START_GROUP = "LeftShoulder"

body = bpy.data.objects.get(BODY_NAME)
if body is None or body.type != "MESH":
    raise RuntimeError("Open the protagonist source .blend first; welded body not found.")

bpy.ops.object.select_all(action="DESELECT")
body.select_set(True)
bpy.context.view_layer.objects.active = body
body.data.use_mirror_x = True
bpy.context.tool_settings.use_auto_normalize = True

group = body.vertex_groups.get(START_GROUP)
if group is None:
    raise RuntimeError("Missing starting vertex group: " + START_GROUP)
body.vertex_groups.active_index = group.index

if body.mode != "OBJECT":
    bpy.ops.object.mode_set(mode="OBJECT")
bpy.ops.object.mode_set(mode="WEIGHT_PAINT")

print("Weight Paint session ready:", BODY_NAME)
print("Start with", START_GROUP, "then inspect and refine these groups:")
for name in (
    "LeftShoulder", "RightShoulder", "LeftArm", "RightArm",
    "LeftForeArm", "RightForeArm", "Spine1", "Hips",
    "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"
):
    if body.vertex_groups.get(name):
        print("  -", name)
print("Paint and visually inspect each pose. This helper does not claim weights are approved.")
