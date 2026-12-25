extends RefCounted
## 孤礁寨（峽灣島寨）：峽灣正中央的岩石島，岸邊又陡又深，只有南邊一條淺灘上得去；背面的小碼頭只有自己人的長船能靠。
## 依據：Leo 2026-12-25 07:17 的第二批據點文案（D 國「峽灣島寨」）；城名、格局暫定。登陸改成涉過淺灘進攻，還沒有坐船登陸。

const RECIPE := {
	"id": "d_castle_isle", "name": "孤礁寨", "kind": "城堡", "nation": "d", "note": "峽灣中央的岩島，只有一處淺灘能登陸",
	"map": 310, "sun": -30.0, "yard": 29.0, "no_flank": [-1.0, 1.0],
	"ring": [Vector2(-36, 34), Vector2(-42, 6), Vector2(-34, -24), Vector2(-10, -38), Vector2(18, -36), Vector2(38, -20), Vector2(42, 8), Vector2(36, 34)], "gate": 0.0,
	"towers": {1: null, 6: null, 3: null}, "side_gates": [[3, 0.5, true, "船門"]], "stairs": [0, 0.5], "ladders": 3,
	"waters": [{"poly": [Vector2(-112, 57), Vector2(-60, 54), Vector2(-52, 42), Vector2(-52, 6), Vector2(-43, -30), Vector2(-12, -49), Vector2(22, -47), Vector2(48, -26), Vector2(53, 8), Vector2(54, 42), Vector2(62, 54), Vector2(112, 57), Vector2(106, 10), Vector2(116, -50), Vector2(104, -160), Vector2(-108, -160), Vector2(-116, -70), Vector2(-104, -10)], "depth": 3.0, "soft": 5.0}, {"poly": [Vector2(-160, 53), Vector2(160, 53), Vector2(160, 100), Vector2(60, 92), Vector2(-50, 95), Vector2(-160, 90)], "depth": 0.5, "soft": 3.0}],
	"scarps": [[[Vector2(-54, 42), Vector2(-50.6, 6), Vector2(-41.8, -28.8), Vector2(-12, -47.2)], 4.4, 0.0, 2.0], [[Vector2(22, -45.4), Vector2(46.6, -25), Vector2(51.6, 8), Vector2(55, 42)], 4.4, 0.0, 2.0]],
	"slopes": [{"dir": Vector2(-1, 0), "from": 102.0, "to": 150.0, "h": 66.0}, {"dir": Vector2(1, 0), "from": 102.0, "to": 150.0, "h": 66.0}],
	"streets": [["dirt", 6.0, [Vector2(0, 34), Vector2(0, 4)]], ["dirt", 4.4, [Vector2(-30, 8), Vector2(32, 8)]], ["dirt", 4.4, [Vector2(24, 8), Vector2(22, -18), Vector2(4, -28), Vector2(5, -46)]]],
	"mods": [
		["lord", 0, 0, 0, {"name": "領主長屋", "opt": {"w": 22.0, "d": 9.0}}], ["barracks", -21, 20, 90, {"name": "船員宿舍"}], ["barracks", 21, 21, -90, {"name": "船員宿舍"}], ["barn", -25, -5, 90], ["part", 14, 5, 0, {"id": "well"}], ["part", -12, 12, 0, {"id": "bonfire"}], ["armoury", 27, -9, -90],
		["harbor", 5, -48, 180, {"n": 2, "gap": 13.0, "ln": 14.0, "ship": "longship", "name": "長船碼頭"}],
		["part", -88, 20, 10, {"id": "longship", "opt": {"y": -0.5}}], ["part", 84, -50, 150, {"id": "longship", "opt": {"y": -0.5}}],
		["part", -70, 34, 30, {"id": "rock", "opt": {"s": 2.6, "y": -0.6}}], ["part", 72, 14, 80, {"id": "rock", "opt": {"s": 3.0, "y": -0.6}}], ["part", -60, -46, 10, {"id": "rock", "opt": {"s": 2.8, "y": -0.6}}], ["part", 60, -66, 130, {"id": "rock", "opt": {"s": 2.2, "y": -0.6}}],
	],
	"places": [["登陸淺灘", 6, 72, "只有這裡上得了岸"]],
	"forest": {"count": 190, "keep_out": 8.0},
}
