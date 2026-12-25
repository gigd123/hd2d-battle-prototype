class_name RoomPartsB
extends RefCounted
## B 國室內專屬的零件；名稱寫進 OWN 就優先於 RoomParts 的同名零件。寫法同 RoomParts（可以直接用 RoomParts.light、flame、pal…）。
## 也可以整面換掉外殼：寫 roof(k, r) 或 wall(k, r, side)，名稱放進 SHELL；r 是整份格局，只想在某幾間換就在裡面判斷、其他轉回 RoomShell。

const L := TownKit.L
const OWN := []
const SHELL := []
