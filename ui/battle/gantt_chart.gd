extends Control

@export var slot_height: float = 24.0
@export var left_padding: float = 8.0
@export var right_padding: float = 8.0
@export var min_time_label_spacing: float = 6.0

const PROCESS_COLORS: Dictionary = {
	"P1": Color(0.32, 0.72, 0.94, 1.0),
	"P2": Color(0.36, 0.84, 0.56, 1.0),
	"P3": Color(0.95, 0.76, 0.31, 1.0),
	"P4": Color(0.88, 0.44, 0.68, 1.0),
	"P5": Color(0.68, 0.52, 0.95, 1.0),
	"P6": Color(0.95, 0.52, 0.35, 1.0)
}

var _segments: Array[Dictionary] = []
var _blank_index: int = -1
var _is_blank_revealed: bool = false
var _highlighted_process: String = ""
var _playhead_progress: float = 1.0
var _hover_index: int = -1
var _is_ticker: bool = false

func set_chart(segments: Array, blank_index: int) -> void:
	_segments = []
	for segment in segments:
		_segments.append(segment)
	_blank_index = blank_index
	_is_blank_revealed = false
	_highlighted_process = ""
	_playhead_progress = 1.0
	_is_ticker = false
	queue_redraw()

func reveal_blank() -> void:
	_is_blank_revealed = true
	_playhead_progress = 0.0
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void:
		_playhead_progress = v
		queue_redraw()
	, 0.0, 1.0, 0.55)

func highlight_process(process_name: String) -> void:
	_highlighted_process = process_name
	queue_redraw()

func set_ticker_phase(t: float) -> void:
	_is_ticker = true
	_is_blank_revealed = true
	_playhead_progress = fmod(t * 0.35, 1.0)
	if _segments.is_empty():
		_segments = [
			{"label": "P1", "start": 0, "end": 3},
			{"label": "P2", "start": 3, "end": 5},
			{"label": "P3", "start": 5, "end": 8},
			{"label": "P1", "start": 8, "end": 10}
		]
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and not _is_ticker and not _segments.is_empty():
		var mp: Vector2 = (event as InputEventMouseMotion).position
		var total_time: float = float(_segments[_segments.size() - 1]["end"])
		if total_time <= 0.0:
			return
		var available_width: float = maxf(32.0, size.x - left_padding - right_padding)
		var found: int = -1
		for i in range(_segments.size()):
			var seg: Dictionary = _segments[i]
			var x: float = left_padding + (float(seg["start"]) / total_time) * available_width
			var w: float = maxf(1.0, ((float(seg["end"]) - float(seg["start"])) / total_time) * available_width)
			if Rect2(x, 4.0, w, slot_height).has_point(mp):
				found = i
				break
		if found != _hover_index:
			_hover_index = found
			if _hover_index >= 0:
				var seg: Dictionary = _segments[_hover_index]
				var lbl: String = "?" if (_hover_index == _blank_index and not _is_blank_revealed) else String(seg["label"])
				tooltip_text = "%s: t=%d -> %d (dur %d)" % [lbl, int(seg["start"]), int(seg["end"]), int(seg["end"]) - int(seg["start"])]
			else:
				tooltip_text = ""
			queue_redraw()

func _color_for_label(label: String) -> Color:
	if label == "IDLE":
		return Color(0.24, 0.27, 0.34, 1.0)
	return PROCESS_COLORS.get(label, Color(0.43, 0.63, 0.92, 1.0))

func _draw() -> void:
	if _segments.is_empty():
		return

	var total_time: float = float(_segments[_segments.size() - 1]["end"])
	if total_time <= 0.0:
		return

	var available_width: float = maxf(32.0, size.x - left_padding - right_padding)
	var y: float = 4.0
	var border_color: Color = Color(0.05, 0.07, 0.11, 1.0)
	var font: Font = get_theme_default_font()
	var font_size: int = maxi(9, get_theme_default_font_size() - 2)
	var time_font_size: int = maxi(8, font_size - 1)
	var timeline_y: float = y + slot_height + 11.0

	var time_marks: Array[Dictionary] = []
	var first_start: float = float(_segments[0]["start"])
	time_marks.append({
		"x": left_padding + (first_start / total_time) * available_width,
		"text": str(int(first_start)),
		"force": true
	})

	for i in range(_segments.size()):
		var segment: Dictionary = _segments[i]
		var start: float = float(segment["start"])
		var finish: float = float(segment["end"])
		var x: float = left_padding + (start / total_time) * available_width
		var w: float = maxf(1.0, ((finish - start) / total_time) * available_width)
		var rect: Rect2 = Rect2(x, y, w, slot_height)

		var raw_label: String = String(segment["label"])
		var is_hidden_blank: bool = (i == _blank_index and not _is_blank_revealed)
		var fill_col: Color = Color(0.18, 0.22, 0.30, 1.0) if is_hidden_blank else _color_for_label(raw_label)

		if not _highlighted_process.is_empty() and raw_label == _highlighted_process and not is_hidden_blank:
			fill_col = fill_col.lightened(0.25)

		draw_rect(rect, fill_col, true)
		if i == _hover_index:
			draw_rect(rect, Color(1.0, 0.95, 0.65, 1.0), false, 1.5)
		elif not _highlighted_process.is_empty() and raw_label == _highlighted_process and not is_hidden_blank:
			draw_rect(rect, Color(0.95, 0.85, 0.35, 1.0), false, 1.5)
		else:
			draw_rect(rect, border_color, false, 1.0)

		var label_text: String = "?" if is_hidden_blank else raw_label
		var text_size: Vector2 = font.get_string_size(label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		if text_size.x + 4.0 <= rect.size.x:
			var text_x: float = clampf(rect.position.x + (rect.size.x - text_size.x) * 0.5, 0.0, size.x - text_size.x)
			var text_pos: Vector2 = Vector2(text_x, rect.position.y + slot_height * 0.66)
			var txt_col: Color = Color(0.95, 0.82, 0.35, 1.0) if is_hidden_blank else Color(0.05, 0.07, 0.10, 1.0)
			if raw_label == "IDLE":
				txt_col = Color(0.82, 0.86, 0.94, 1.0)
			draw_string(font, text_pos, label_text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, txt_col)

		time_marks.append({
			"x": rect.position.x + rect.size.x,
			"text": str(int(finish)),
			"force": i == _segments.size() - 1
		})

	if _playhead_progress > 0.0 and _playhead_progress < 1.0:
		var px: float = left_padding + _playhead_progress * available_width
		draw_line(Vector2(px, y - 2.0), Vector2(px, y + slot_height + 2.0), Color(0.98, 0.86, 0.38, 0.95), 2.0)

	if _is_ticker:
		return

	var midpoint_time: float = total_time * 0.5
	var midpoint_index: int = 0
	var best_distance: float = INF
	for i in range(time_marks.size()):
		var value: float = String(time_marks[i]["text"]).to_float()
		var distance: float = absf(value - midpoint_time)
		if distance < best_distance:
			best_distance = distance
			midpoint_index = i
	time_marks[midpoint_index]["force"] = true

	var selected_marks: Array[Dictionary] = []
	for mark in time_marks:
		var mark_text: String = String(mark["text"])
		var mark_x: float = float(mark["x"])
		var force_draw: bool = bool(mark["force"])
		var mark_size: Vector2 = font.get_string_size(mark_text, HORIZONTAL_ALIGNMENT_LEFT, -1, time_font_size)
		var left: float = clampf(mark_x - mark_size.x * 0.5, 0.0, size.x - mark_size.x)
		var right: float = left + mark_size.x

		if selected_marks.is_empty():
			selected_marks.append({"text": mark_text, "left": left, "right": right, "force": force_draw})
			continue

		var prev: Dictionary = selected_marks[selected_marks.size() - 1]
		var overlaps_prev: bool = left < float(prev["right"]) + min_time_label_spacing
		if overlaps_prev and not force_draw:
			continue
		if overlaps_prev and force_draw:
			while not selected_marks.is_empty():
				var last_mark: Dictionary = selected_marks[selected_marks.size() - 1]
				if left >= float(last_mark["right"]) + min_time_label_spacing or bool(last_mark["force"]):
					break
				selected_marks.pop_back()

		selected_marks.append({"text": mark_text, "left": left, "right": right, "force": force_draw})

	var row_last_right: Array[float] = [-INF, -INF]
	for mark in selected_marks:
		var left: float = float(mark["left"])
		var right: float = float(mark["right"])
		var row: int = 0 if left >= row_last_right[0] + min_time_label_spacing else (1 if left >= row_last_right[1] + min_time_label_spacing else -1)
		if row == -1:
			if not bool(mark["force"]):
				continue
			row = 0
		draw_string(font, Vector2(left, timeline_y + row * 9.0), String(mark["text"]), HORIZONTAL_ALIGNMENT_LEFT, -1.0, time_font_size, Color(0.84, 0.88, 0.94, 1.0))
		row_last_right[row] = maxf(row_last_right[row], right)
