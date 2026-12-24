class_name Order
extends RefCounted
enum St { DISPONIBLE, ACEPTADO, EN_RECOGIDA, RECOGIDO, EN_TRANSITO, ENTREGADO, CANCELADO, FALLIDO }
const ST_NAMES := ["Disponible", "Aceptado", "En recogida", "Recogido", "En tránsito", "Entregado", "Cancelado", "Fallido"]
var id := 0
var type: OrderDef
var shop: ShopDef
var client := ""
var item := ""
var lot := 0               ## índice del solar de destino
var pickup := Vector2.ZERO
var dest := Vector2.ZERO
var address := ""
var sector := ""
var reward := 0
var distance := 0.0
var time_limit := 60.0
var difficulty := 1        ## 1..3
var urgent := false
var expires := 0.0         ## minuto de juego
var state := St.DISPONIBLE
# Seguimiento
var time_left := 0.0
var integrity := 1.0
var hits := 0
var reds := 0
var driven := 0.0

func picked() -> bool: return state == St.RECOGIDO or state == St.EN_TRANSITO
func live() -> bool: return state >= St.ACEPTADO and state <= St.EN_TRANSITO
func target() -> Vector2: return dest if picked() else pickup

## Evaluación final. No toca el estado global, solo calcula.
func evaluate(multi: bool) -> Dictionary:
	var t := clampf(time_left / time_limit, -1.0, 1.0)
	var late := time_left < 0.0
	var s_time := 1.0 if t > 0.22 else (0.75 + t if t > 0 else maxf(0.0, 0.5 + t))
	var s_care := clampf(1.0 - (1.0 - integrity) * 1.4, 0.0, 1.0)
	var s_drive := clampf(1.0 - hits * 0.18 - reds * 0.2, 0.0, 1.0)
	var s_route := clampf(1.35 - driven / maxf(distance, 60.0) * 0.35, 0.5, 1.0)
	var score := s_time * 0.35 + s_care * 0.33 + s_drive * 0.22 + s_route * 0.10
	var pay := float(reward)
	if late: pay *= clampf(0.75 + t * 0.5, 0.4, 0.75)
	pay *= lerpf(0.55, 1.0, s_care)
	var perfect := not late and integrity > 0.96 and hits == 0 and reds == 0
	var tip := reward * 0.3 * maxf(0.0, score - 0.45) * (1.0 + Events.sum("tips")) if not late else 0.0
	var clean := reward * 0.12 if hits == 0 and reds == 0 else 0.0
	var mult := reward * (0.12 + State.skill_sum("multi")) if multi else 0.0
	return {"score": score, "stars": clampi(roundi(score * 5.0), 1, 5), "pay": roundi(pay), "tip": roundi(tip), "clean": roundi(clean), "multi": roundi(mult), "total": roundi(pay) + roundi(tip) + roundi(clean) + roundi(mult),
		"late": late, "perfect": perfect, "xp": roundi(type.xp * (0.6 + score * 0.6) * (1.0 + distance / 1500.0)), "rep": (1.6 * score - 0.5) if not late else -0.8, "time": s_time, "care": s_care, "drive": s_drive}
