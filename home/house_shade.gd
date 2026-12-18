extends RefCounted
## Low frequency ambient shadows for the fixed layout, shared by both graphics
## profiles. Four texels per metre, built once on level entry. Moving objects
## and breakables keep their own contact shadows.
const ORIGIN := Vector2(8,16)
var map := Image.create(1024,128,false,Image.FORMAT_RG8)

func stamp(x: float,z: float,w: float,d: float,feather: float,weight: float) -> void:
	var center := (Vector2(x,z)+ORIGIN)*4
	var half_size := Vector2(w,d)*2
	var reach := half_size+Vector2.ONE*(4*feather+1)
	for j in range(maxi(0,floori(center.y-reach.y)),mini(map.get_height(),ceili(center.y+reach.y))):
		for i in range(maxi(0,floori(center.x-reach.x)),mini(map.get_width(),ceili(center.x+reach.x))):
			var delta := (Vector2(i+.5,j+.5)-center).abs()-half_size
			var distance := delta.max(Vector2.ZERO).length()
			var strength := weight*(1.-smoothstep(0.,feather*4.,distance))
			map.set_pixel(i,j,Color(minf(1.-strength,map.get_pixel(i,j).r),0,0))

func build(course: Dictionary) -> ImageTexture:
	map.fill(Color.WHITE)
	for i in range(1,course.steps.size()):
		var step: Array = course.steps[i]
		var sign_x := signf(float(step[1])-float(course.steps[i-1][1]))
		if sign_x!=0:
			stamp(step[0]+sign_x*.54,0,1.07,21.,1.24,.34)
	if course.has("start_room"):
		stamp(0,-5.56,11.6,2.77,1.35,.49)
	for ledge in course.ledges:
		var z := float(ledge[3]) if ledge.size()>3 else 0.
		stamp(ledge[0],z,ledge[2]*.73,1.67,1.48,.35)
	for deck in course.orbit.decks:
		var grounded: bool = deck.size()>4 and deck[4] in ["closet","library"]
		stamp(deck[0],deck[1],deck[3]*(.95 if grounded else .72),2.21 if grounded else 1.66,1.07 if grounded else 1.48,.51 if grounded else .47)
	for step in course.steps:
		if step.size()>2 and step[2]=="shelf":
			stamp(step[0]-2,0,1.92,1.7,1.28,.34)
	for row in course.get("furnishings",[]):
		stamp(row[1],row[2],(2.44 if row[0]=="record_console" else .85)*row[3],.71*row[3],.76,.29)
	for row in course.get("decor",[]):
		if row[0].begins_with("rug"): stamp(row[1],row[2],3.24*row[3],1.82*row[3],.83,.12)
	# Channel G records which wall bays actually contain a clerestory.
	for n in range(ceili(course.exit/12.)+1):
		var x := n*12
		var stage := int(course.cp.filter(func(v):return x>=v).size())
		var options: Array = course.sets[stage]
		var mesh: String = course.start_room if n==0 and course.has("start_room") else options[n%options.size()]
		var window := float(mesh in ["cellar_hq","cellar_movies","cellar_parlor","cellar_stacks","cellar_washday"])
		for i in range((x+8)*4-1,(x+8)*4+1):
			for j in [63,64]:
				map.set_pixel(i,j,Color(map.get_pixel(i,j).r,window,0))
	return ImageTexture.create_from_image(map)
