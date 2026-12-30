extends "res://tests/batyr_journey.gd"

func run()->void:
	if not OS.get_cmdline_user_args().has("isolated"):
		push_error("Run only with an isolated APPDATA and -- isolated.")
		quit(1)
		return
	var p=root.get_node("BatyrProgress")
	p.ranks=[0,0]
	p.balance=70
	for part in 2:
		for i in 5:check(p.buy(part),"Failed to buy equipment")
		check(p.equip(part,1+part*3),"Failed to change style")
	check(p.balance==0,"Wrong total price")
	print("Upgraded campaign: levels ",p.ranks," styles ",p.styles)
	await super.run()
	check(p.balance==50,"Wrong reward total for five chapters")
	print("Five chapter rewards: ",p.balance)
	quit(int(errors>0))

