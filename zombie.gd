extends CharacterBody3D

@export var speed = 4.0
@export var gravity = 20.0 
@export var attack_damage: int = 1
@export var attack_rate: float = 1.0  # معدل الضرب: ضربة واحدة كل 1 ثانية

@onready var navigation_agent_3d: NavigationAgent3D = $NavigationAgent3D
@onready var player: CharacterBody3D = $"../player"

var attack_timer: float = 0.0

func _ready() -> void:
	var anim_player = find_child("AnimationPlayer")
	if anim_player:
		anim_player.play("mixamo_com")

func _physics_process(delta: float) -> void:
	# 1. الجاذبية للتثبيت بالأرض
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -1.0 

	# 2. تتبع الهدف
	if player and navigation_agent_3d:
		navigation_agent_3d.target_position = player.global_position

	# 3. حساب مسار الحركة والملاحة
	if navigation_agent_3d and not navigation_agent_3d.is_navigation_finished():
		var next_path_pos = navigation_agent_3d.get_next_path_position()
		var current_pos = global_transform.origin
		
		var dir = (next_path_pos - current_pos).normalized()
		dir.y = 0
		dir = dir.normalized()
		
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
		
		# الالتفات الناعم والآمن نحو الاتجاه الصحيح للركض
		if velocity.length() > 0.2:
			var target_angle = atan2(velocity.x, velocity.z)
			rotation.y = lerp_angle(rotation.y, target_angle, delta * 10.0)
			
		# --- تفعيل الهجوم التلقائي عند التلامس والاقتراب المباشر ---
		if player:
			var distance_to_player = global_position.distance_to(player.global_position)
			if distance_to_player < 1.6:  # إذا اقترب لدرجة التلامس
				attack_timer += delta
				if attack_timer >= attack_rate:
					hit_player()
					attack_timer = 0.0
			else:
				# جاهز للضرب فور الوصول في المرة القادمة
				attack_timer = attack_rate
	else:
		velocity.x = move_toward(velocity.x, 0, speed)
		velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()

# دالة إرسال الهجوم وإحداث الضرر في اللاعب
func hit_player() -> void:
	if player and player.has_method("take_damage"):
		player.take_damage(attack_damage)
