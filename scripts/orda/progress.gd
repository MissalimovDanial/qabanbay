extends Node
## This ledger is deliberately independent of chapter unlocks and voice settings.
const PATH:="user://player_progress.cfg"
const PRICES:=[3,5,7,9,11]
const STORY:=10
const WAVE:=2
const TRIAL:=5
var days:Dictionary={}
var balance:=0
var record:=0
var ranks:=[0,0]
var styles:=[0,0]
var victories:Dictionary={}
var mode:=0
var trial:=0
var write_error:=false
var data:=ConfigFile.new()

func _ready()->void:
	var err:=data.load(PATH)
	if err!=OK and err!=ERR_FILE_NOT_FOUND:
		write_error=true
		push_error("Cannot read "+PATH)
		return
	days=data.get_value("calendar","visits",{})
	balance=maxi(0,data.get_value("purse","asyks",0))
	record=maxi(0,data.get_value("arena","record",0))
	victories=data.get_value("arena","victories",{})
	for i in 2:
		var part:String=["armor","spear"][i]
		ranks[i]=clampi(data.get_value(part,"rank",0),0,5)
		styles[i]=clampi(data.get_value(part,"style",0),0,4)
	visit()

func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_RESUMED and is_node_ready():visit()

func visit(date:String=Time.get_date_string_from_system())->void:
	if days.has(date) or write_error:return
	days[date]=true
	_save()

func age(count:int)->int:
	return int(count>=15)+int(count>=40)+int(count>=70)+int(count>=90)

func _save()->bool:
	if write_error:return false
	data.set_value("calendar","visits",days)
	data.set_value("purse","asyks",balance)
	data.set_value("arena","record",record)
	data.set_value("arena","victories",victories)
	for i in 2:
		var part:String=["armor","spear"][i]
		data.set_value(part,"rank",ranks[i])
		data.set_value(part,"style",styles[i])
	write_error=data.save(PATH)!=OK
	if write_error:push_error("Cannot save "+PATH)
	return not write_error

func reward(kind:String,n:int)->int:
	if write_error or n<1:return 0
	var amount:=0
	var key:=kind+str(n)
	var old_best:=record
	match kind:
		"chapter":
			if n>5:return 0
			amount=STORY
		"wave":
			amount=WAVE
			record=maxi(record,n)
		"trial":
			if n>3:return 0
			amount=TRIAL
		_:return 0
	if kind!="wave":victories[key]=int(victories.get(key,0))+1
	balance+=amount
	if _save():return amount
	balance-=amount
	record=old_best
	if kind!="wave":victories[key]-=1
	return 0

func cost(part:int)->int:
	return PRICES[ranks[part]] if ranks[part]<5 else 0

func buy(part:int)->bool:
	if part not in [0,1] or write_error:return false
	var price:=cost(part)
	if price<=0 or balance<price:return false
	balance-=price
	ranks[part]+=1
	if _save():return true
	balance+=price
	ranks[part]-=1
	return false

func equip(part:int,style:int)->bool:
	if part not in [0,1] or style<0 or style>4 or write_error:return false
	var old:int=styles[part]
	styles[part]=style
	if _save():return true
	styles[part]=old
	return false

func pierces(block_number:int)->bool:
	# Spread successful penetrations evenly, with no random rolls.
	return (block_number*ranks[1])/5 > ((block_number-1)*ranks[1])/5
