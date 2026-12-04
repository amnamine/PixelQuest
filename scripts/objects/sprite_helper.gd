class_name SpriteHelper
extends RefCounted

const BASE_TILES: String = "res://assets/kenney/pixel-platformer/Tilemap/tilemap_packed.png"
const CHARS_SHEET: String = "res://assets/kenney/pixel-platformer/Tilemap/tilemap-characters_packed.png"
const FOOD_SHEET: String = "res://assets/kenney/pixel-platformer-food-expansion/Tilemap/tilemap_packed.png"
const FARM_SHEET: String = "res://assets/kenney/pixel-platformer-farm-expansion/Tilemap/tilemap_packed.png"
const BLOCKS_STONE: String = "res://assets/kenney/pixel-platformer-blocks/Tilemap/stone_packed.png"
const INDUST_SHEET: String = "res://assets/kenney/pixel-platformer-industrial-expansion/Tilemap/tilemap_packed.png"


static func make_atlas(sheet_path: String, col: int, row: int, tile_w: int = 18, tile_h: int = 18) -> Texture2D:
	if not ResourceLoader.exists(sheet_path):
		return make_fallback(tile_w, tile_h, Color(0.9, 0.4, 0.8))
	var tex := load(sheet_path) as Texture2D
	if tex == null:
		return make_fallback(tile_w, tile_h, Color(0.9, 0.4, 0.8))
	var atlas := AtlasTexture.new()
	atlas.atlas = tex
	atlas.region = Rect2(col * tile_w, row * tile_h, tile_w, tile_h)
	return atlas


static func make_fallback(w: int, h: int, color: Color) -> Texture2D:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(color)
	return ImageTexture.create_from_image(img)


static func spawn_popup(parent: Node, world_pos: Vector2, text: String, color: Color = Color(1.0, 0.95, 0.4)) -> void:
	if parent == null:
		return
	var lbl := Label.new()
	lbl.text = text
	lbl.position = world_pos + Vector2(-18, -22)
	lbl.z_index = 60
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.12))
	lbl.add_theme_constant_override("outline_size", 2)
	parent.add_child(lbl)
	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 20.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.55).set_delay(0.15)
	tw.chain().tween_callback(lbl.queue_free)
