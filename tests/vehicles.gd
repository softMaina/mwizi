extends SceneTree

func _initialize():
	var fleet=preload("res://traffic.gd").new()
	var plates=[]
	for kind in [2,3,4,5,7,8]:
		for side in ([0] if kind in [2,4] else [-1,0,1]):
			var car=fleet.make(kind,side)
			var plate=""
			var tires=0
			for child in car.get_children():
				if child is Label3D and child.text.begins_with("K") and child.text.contains(" "):
					if plate!="": assert(plate==child.text)
					plate=child.text
				if child.name.begins_with("Wheel"):
					tires+=1
					var bounds=child.get_child(0).get_aabb()
					assert(absf(bounds.position.y+child.position.y)<.002)
			assert(tires==4 and plate!="" and not plates.has(plate))
			plates.append(plate)
			if side!=0:
				assert(car.has_node("Phone"))
				var phone=car.get_node("Phone")
				assert(side*phone.position.x>.98 and phone.position.y>1.)
			assert(car.get_node("Panels").get_aabb().size.z>3.97)
			fleet.roll(car,3.,true,true)
			assert(car.get_node("Brakes").visible)
			fleet.roll(car,5.,false,true)
			assert(not car.get_node("Brakes").visible)
			car.free()
	fleet.dispose()
	print("PASS: tyres, plates, brakes, body dimensions and phone variants for six vehicle types")
	quit()
