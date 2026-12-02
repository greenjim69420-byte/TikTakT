-- 2026-12-02_shared_bank_proc.sql (SHAREBANK2): the shared bank was always empty for every character except the holder.
-- The GameServer reads 21 columns from P_GItem_GET_BankItem_New; the old procedure returned 19. Safe to run again.
SET NOCOUNT ON;
USE Game01;
GO
-- SHAREBANK2 2026-12-02: the GameServer (SERV_BATTLE_FIELD_BOSS) fetches 21 columns: Socket5 + ExpandedSocketNum after Socket4.
-- The old 19-column result made every row throw "DB Query Exception" (GSGameDBThread.cpp FETCH_DATA) -> shared bank always empty.
ALTER PROC [dbo].[P_GItem_GET_BankItem_New]
	@UnitUID			bigint
AS
	SET NOCOUNT ON

	SELECT
		ITM.ItemUID
	,	ITM.ItemID
	,   ITM.UsageType
	,	ISNULL(ITM.Quantity, 0) AS Quantity
	,	ISNULL(ITM.Endurance, -1) AS Endurance
	,	ISNULL(PER.Period, 0) AS Period
	,	PER.ExpirationDate
	,	ISNULL(ENC.Elevel, 0) AS Elevel
	,	ISNULL(SOC.Socket1, 0) AS Socket1
	,	ISNULL(SOC.Socket2, 0) AS Socket2
	,	ISNULL(SOC.Socket3, 0) AS Socket3
	,	ISNULL(SOC.Socket4, 0) AS Socket4
	,	ISNULL(SOC.Socket5, 0) AS Socket5
	,	ISNULL(ITM.ExpandedSocketNum, ISNULL(SOC.ExpandedSocketNum, 0)) AS ExpandedSocketNum
	,	ISNULL(RSC.Socket1, 0) AS RSocket1
	,	ISNULL(RSC.Socket2, 0) AS RSocket2
	,	ISNULL(RSC.Socket3, 0) AS RSocket3
	,	ISNULL(RSC.Socket4, 0) AS RSocket4
	,	ISNULL(RSC.Socket5, 0) AS RSocket5
	,	ITM.InventoryCategory
	,	ITM.SlotID
	FROM dbo.GItem						AS ITM WITH(NOLOCK)
	LEFT OUTER JOIN dbo.GItemEnchant	AS ENC WITH(NOLOCK) ON ENC.UnitUID = @UnitUID AND ITM.ItemUID = ENC.ItemUID
	LEFT OUTER JOIN dbo.GItemPeriod		AS PER WITH(NOLOCK) ON PER.UnitUID = @UnitUID AND ITM.ItemUID = PER.ItemUID
	LEFT OUTER JOIN dbo.GItemSocket		AS SOC WITH(NOLOCK) ON SOC.UnitUID = @UnitUID AND ITM.ItemUID = SOC.ItemUID
	LEFT OUTER JOIN dbo.GItemSocket_Random	AS RSC WITH(NOLOCK) ON RSC.UnitUID = @UnitUID AND ITM.ItemUID = RSC.ItemUID
	WHERE ITM.UnitUID = @UnitUID
		AND ITM.Inventorycategory = 8

GO
