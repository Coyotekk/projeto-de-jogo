extends CanvasLayer
## HUD simples: barra de vida e de stamina. As barras são criadas pelo código,
## então só precisa anexar esse script num nó CanvasLayer.

@export var bar_size := Vector2(320, 22)
@export var margin := Vector2(30, 30)
@export var spacing := 8.0
@export var health_color := Color(0.877, 0.0, 0.0, 1.0)
@export var stamina_color := Color(0.0, 0.932, 0.085, 1.0)
@export var health_smooth_speed := 8.0

var _health_bar: ProgressBar
var _stamina_bar: ProgressBar
var _health_target := 0.0


func _ready() -> void:
	_health_bar = _make_bar(health_color, margin)
	_stamina_bar = _make_bar(stamina_color, margin + Vector2(0, bar_size.y + spacing))

	# espera 1 frame pra garantir que o player já está pronto
	await get_tree().process_frame
	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null:
		push_warning("HUD: nenhum nó no grupo 'player' encontrado")
		return

	var stats := player.stats
	stats.health_changed.connect(_on_health_changed)
	stats.stamina_changed.connect(_on_stamina_changed)

	# valores iniciais (sem animação)
	_health_bar.max_value = stats.max_health
	_health_bar.value = stats.health
	_health_target = stats.health
	_stamina_bar.max_value = stats.max_stamina
	_stamina_bar.value = stats.stamina


func _process(delta: float) -> void:
	# a vida desce/sobe suave em vez de pular
	if _health_bar:
		var weight := 1.0 - exp(-health_smooth_speed * delta)
		_health_bar.value = lerpf(_health_bar.value, _health_target, weight)


func _on_health_changed(current: float, maximum: float) -> void:
	_health_bar.max_value = maximum
	_health_target = current


func _on_stamina_changed(current: float, maximum: float) -> void:
	_stamina_bar.max_value = maximum
	_stamina_bar.value = current


func _make_bar(color: Color, pos: Vector2) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = bar_size
	bar.position = pos
	bar.size = bar_size

	var fill := StyleBoxFlat.new()
	fill.bg_color = color

	var back := StyleBoxFlat.new()
	back.bg_color = Color(0, 0, 0, 0.6)
	back.border_color = Color(0, 0, 0, 0.9)
	back.set_border_width_all(2)

	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", back)
	add_child(bar)
	return bar
