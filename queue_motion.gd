extends RefCounted

# Metres advanced in one twelve-second cycle. A stopped queue holds for
# five seconds, eases away, creeps at 2.4 m/s and brakes back to rest.
const PERIOD=12.0
const CRUISE=2.4

static func travel(time:float)->float:
	var t=fposmod(time,PERIOD)
	var d=floor(time/PERIOD)*12.0
	if t<5: return d
	if t<7: return d+0.6*(t-5)*(t-5)
	if t<10: return d+CRUISE*(t-6)
	return d+12.0-0.6*(12-t)*(12-t)

static func velocity(time:float)->float:
	var t=fposmod(time,PERIOD)
	return clampf(minf(t-5,12-t)*1.2,0,CRUISE)

static func braking(time:float)->bool:
	var t=fposmod(time,PERIOD)
	return t<5 or t>=10

# Each lane samples its own clock. Scaling both axes preserves speed and
# a common mean flow, so queues cannot drift into the group ahead.
static func new_lanes()->Array:
	var lanes=[]
	var phases=[0.9,3.5,7.2,9.5]
	phases.shuffle()
	for phase in phases:
		lanes.append({"period":randf_range(6.3,7.65),"start":phase+randf_range(-0.52,0.52)})
	return lanes

static func lane_time(lane,time:float,delay:float)->float:
	return lane.start+(time+delay)*PERIOD/lane.period

static func deviation(lane,t:float)->float:
	# The midpoint of travel(t) - t is -2.5 metres for the reference wave.
	return (travel(t)-t+2.5)*lane.period/PERIOD
