# TFFD food builder for Blender (run inside Blender via the Blender MCP).
# build_food(name, vox, colors): vox = {(x, y, z): colourKey} of 1-unit cubes (Z up),
# colors = {colourKey: (r, g, b) 0-255 sRGB}. Makes one mesh object per colour in a
# collection named `name`, with inner faces removed and a Roblox-style stud (8-sided bump)
# on every exposed face except the bottom (like SurfaceType.Studs on the dinos).
# Usage in Blender: exec(open(r"C:\Users\17457\Documents\Roblox Game\assets\models\food_builder.py").read())
import bpy, bmesh, math
from mathutils import Vector


def srgb_to_lin(c):
    c = c / 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def make_mat(name, rgb):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*[srgb_to_lin(v) for v in rgb], 1)
    bsdf.inputs["Roughness"].default_value = 0.55
    return m


NORMALS = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]


def build_food(name, vox, colors, stud_r=0.3, stud_h=0.1, seg=8):
    coll = bpy.data.collections.get(name) or bpy.data.collections.new(name)
    if coll.name not in bpy.context.scene.collection.children:
        bpy.context.scene.collection.children.link(coll)
    for o in list(coll.objects):
        bpy.data.objects.remove(o, do_unlink=True)
    objs = []
    for key, rgb in colors.items():
        bm = bmesh.new()
        for (x, y, z), k in vox.items():
            if k != key:
                continue
            c = Vector((x, y, z))
            for n in NORMALS:
                if (x + n[0], y + n[1], z + n[2]) in vox:
                    continue
                nv = Vector(n)
                t1 = Vector((n[1], n[2], n[0]))
                t2 = nv.cross(t1)
                fc = c + nv * 0.5
                vs = [bm.verts.new(fc + (t1 * a + t2 * b) * 0.5) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
                f = bm.faces.new(vs)
                if f.normal.dot(nv) < 0:
                    f.normal_flip()
                if n == (0, 0, -1):
                    continue  # bottom = inlet, no stud
                angles = [i * 2 * math.pi / seg + math.pi / seg for i in range(seg)]
                ring0 = [bm.verts.new(fc + (t1 * math.cos(a) + t2 * math.sin(a)) * stud_r) for a in angles]
                ring1 = [bm.verts.new(v.co + nv * stud_h) for v in ring0]
                top = bm.faces.new(ring1)
                if top.normal.dot(nv) < 0:
                    top.normal_flip()
                for i in range(seg):
                    j = (i + 1) % seg
                    s = bm.faces.new((ring0[i], ring0[j], ring1[j], ring1[i]))
                    if s.normal.dot((ring0[i].co + ring0[j].co) / 2 - fc) < 0:
                        s.normal_flip()
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
        me = bpy.data.meshes.new(f"{name}_{key}")
        bm.to_mesh(me)
        bm.free()
        ob = bpy.data.objects.new(f"{name}_{key}", me)
        ob.data.materials.append(make_mat(f"{name}_{key}", rgb))
        coll.objects.link(ob)
        objs.append(ob)
    save_voxels(name, vox, colors)
    return objs


VOXEL_DIR = r"C:\Users\17457\Documents\Roblox Game\assets\models\food_voxels"


def save_voxels(name, vox, colors):
    # Writes food_voxels/<name>.json: the block list Studio rebuilds the food from
    # (see food_rebuild.luau). Blender (x, y, z) with Z up.
    import json, os
    os.makedirs(VOXEL_DIR, exist_ok=True)
    data = {
        "name": name,
        "colors": {k: list(v) for k, v in colors.items()},
        "blocks": [[x, y, z, k] for (x, y, z), k in sorted(vox.items(), key=lambda i: (i[0][2], i[0][1], i[0][0]))],
    }
    with open(os.path.join(VOXEL_DIR, name + ".json"), "w") as f:
        json.dump(data, f, indent=1)


bpy.app.driver_namespace["tffd_build_food"] = build_food
