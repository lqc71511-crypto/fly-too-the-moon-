extends Node

var game: Node
var failures: Array[String] = []

func check(ok: bool, label: String) -> void:
 print(("PASS " if ok else "FAIL ")+label)
 if not ok: failures.append(label)

func drop_speed(height: float) -> float:
 game.state=3
 game.trap_stopped=false
 game.first_touch_x=-1.0
 game.bounce_count=0
 game.bounce_apex=game.FLOOR_Y+height
 game.pos=Vector2(-10000.0,game.FLOOR_Y+height)
 game.vel=Vector2(20.0,0.0)
 game.skill_time=0.0
 for i in range(12000):
  game.simulate(1.0/120.0)
  if game.bounce_count>0: return game.vel.y
 return -1.0

func _ready() -> void:
 game=load("res://Main.tscn").instantiate()
 add_child(game)
 game.test_mode=true
 game.set_process(false)
 game.fish=game.make_fish(game.FISH[game.GRASS_FISH_INDEX])
 game.launch_lv=1; game.cannon_lv=1
 game.begin_run()
 game.start_charge(); game.charge=0.8; game.angle=48.0
 var predicted: Array=game.predict_points(0.8,48.0,6000)
 game.release_charge()
 var vx: float=game.vel.x
 for i in range(120):
  game.simulate(1.0/120.0)
 check(absf(game.vel.x-vx)<0.01,"飞行水平速度保持")
 for i in range(12000):
  if game.first_touch_x>=0.0: break
  game.simulate(1.0/120.0)
 var px: float=Vector2(predicted[-1]).x
 check(game.first_touch_x>0.0 and absf(game.first_touch_x-px)/maxf(px,1.0)<0.02,"预览与实飞首触地一致")
 var low:=drop_speed(20.0)
 var mid:=drop_speed(100.0)
 var high:=drop_speed(300.0)
 print("DROP_REBOUND 20m=%.2f 100m=%.2f 300m=%.2f" % [low,mid,high])
 check(low>0.0 and mid>low and high>mid,"落差越大反弹越强")
 check(game.bounce_restitution(100.0,2)<game.bounce_restitution(100.0,0),"连续反弹衰减")
 print("LAUNCH_FEEL_TEST ","PASS" if failures.is_empty() else str(failures))
 if DisplayServer.get_name()=="headless":
  get_tree().quit(0 if failures.is_empty() else 1)
  return
 # 可视化演示使用真实游戏的蓄力、发射和助推逻辑。
 game.reset_round()
 game.set_process(true)
 await get_tree().create_timer(1.0).timeout
 game.start_charge()
 while game.charge<0.8 and game.state==2:
  await get_tree().process_frame
 game.release_charge()
 await get_tree().create_timer(1.3).timeout
 if game.state==3: game.use_boost()
 while game.state==3:
  await get_tree().process_frame
 print("DEMO_RESULT distance=%.1f peak=%.1f bounces=%d" % [game.distance,game.height_peak,game.bounce_count])
