extends Node

class_name CameraShakeComponent

@export var camera: Camera3D
@export var camera_holder: Node3D

# How much we want the shake to be up rather than to the sides
var hor_vert_ratio : float = .2
var active_tweens = 0
var last_finished_tween = 0.

#this one gets launched when  we are done shooting and killed whenever we start shooting again
var back_to_base_tween: Tween = null

func random_shake_up(strength: float):
	active_tweens += 1
	if back_to_base_tween and back_to_base_tween.is_running():
		back_to_base_tween.kill()
	var random_vec: Vector2 = Vector2(1., randf() * 2 - 1)
	random_vec.y *= hor_vert_ratio
	var offset_2D = random_vec * strength * .1
	var offset_3D = Vector3(offset_2D.x,offset_2D.y, 0.)
	
	var time_up = .05
	var time_down = time_up*2
	var init_pos = camera_holder.position
	var pos_tween = create_tween()
	pos_tween.tween_property(camera_holder, "rotation", camera_holder.rotation + offset_3D, time_up).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await pos_tween.finished
	active_tweens -= 1
	last_finished_tween = Time.get_ticks_msec()

func _process(delta: float) -> void:
	if active_tweens > 0:
		return
	if !back_to_base_tween || !back_to_base_tween.is_running():
		var dist = camera_holder.position.length()
		back_to_base_tween = create_tween()
		back_to_base_tween.tween_property(camera_holder, "rotation", Vector3(0.,0.,0.), .1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		
