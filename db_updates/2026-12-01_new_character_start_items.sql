-- db_new_char_start_items.sql (2026-12-01, NCSTART; user: "after launching the game, on character creation is getting no response from server",
-- reproduced with Noah). Game01.dbo.GBase_Item had starting items only for the 9 original characters. gup_create_unit_set_promotion
-- requires exactly 5 promotion costume pieces, so creating Laby / Lithia / Noah / Rose / Ain / Lu-Ciel failed after the unit row was made
-- (half-made unit, client: "no character data"). Each newer character now gets what the originals get:
--   slots 1/3/5/7/9 = Beginner's Cobo top / bottom / gloves / shoes / weapon (UsageType 1, Endurance 10000)
--   slots 2/4/6/8/10 = Promotion top / bottom / gloves / shoes / weapon (UsageType 0, Endurance -1)
-- Noah has no Promotion Gloves in the data: Noah Basic Gloves 43098 instead. Lu/Ciel: Lu's pieces + the Cobo dual-weapon set.
-- Safe to run again (replaces these six classes' rows). Undo: DELETE FROM dbo.GBase_Item WHERE UnitClass IN (52, 131, 144, 157, 170, 183);
SET NOCOUNT ON;
USE Game01;
DELETE FROM dbo.GBase_Item WHERE UnitClass IN (52, 131, 144, 157, 170, 183);
INSERT INTO dbo.GBase_Item (UnitClass, ItemID, InventoryCategory, SlotID, UsageType, Quantity, Endurance)
SELECT c, i, 9, s, CASE WHEN s % 2 = 1 THEN 1 ELSE 0 END, 0, CASE WHEN s % 2 = 1 THEN 10000 ELSE -1 END
FROM ( VALUES
	-- Laby (52): Cobo Black Forest / Laby Promotion
	(52, 1, 118139), (52, 3, 118140), (52, 5, 118141), (52, 7, 118142), (52, 9, 118138),
	(52, 2, 42901), (52, 4, 42902), (52, 6, 42903), (52, 8, 42904), (52, 10, 42900),
	-- Lithia (131): Cobo Treasure Hunter / Lithia Promotion
	(131, 1, 118325), (131, 3, 118326), (131, 5, 118327), (131, 7, 118328), (131, 9, 118324),
	(131, 2, 43776), (131, 4, 43777), (131, 6, 43778), (131, 8, 43779), (131, 10, 43775),
	-- Noah (144): Cobo Faint Memory / Noah Promotion (gloves = Noah Basic Gloves)
	(144, 1, 118194), (144, 3, 118195), (144, 5, 118196), (144, 7, 118197), (144, 9, 118193),
	(144, 2, 43103), (144, 4, 43104), (144, 6, 43098), (144, 8, 43106), (144, 10, 43102),
	-- Rose (157): Cobo's Heavenly (guns) / Rose Promotion
	(157, 1, 113307), (157, 3, 113308), (157, 5, 113309), (157, 7, 113310), (157, 9, 113306),
	(157, 2, 42028), (157, 4, 42029), (157, 6, 42030), (157, 8, 42031), (157, 10, 42027),
	-- Ain (170): Cobo Heavenly (pendulum) / Ain Promotion
	(170, 1, 113313), (170, 3, 113314), (170, 5, 113315), (170, 7, 113316), (170, 9, 113312),
	(170, 2, 42132), (170, 4, 42133), (170, 6, 42134), (170, 8, 42135), (170, 10, 42131),
	-- Lu/Ciel (183): Cobo for Beginners (dual weapon) / Lu Promotion
	(183, 1, 113301), (183, 3, 113302), (183, 5, 113303), (183, 7, 113304), (183, 9, 113300),
	(183, 2, 41891), (183, 4, 41892), (183, 6, 41893), (183, 8, 41894), (183, 10, 41890)
) AS v(c, s, i);
SELECT UnitClass, COUNT(*) AS items FROM dbo.GBase_Item WHERE UnitClass IN (52, 131, 144, 157, 170, 183) GROUP BY UnitClass ORDER BY UnitClass;
