--!strict
-- Pure receipt logic with no Roblox services, so Lune can test it. See init.server.luau for the wiring.

local Receipts = {}

export type Receipt = { PurchaseId: string, PlayerId: number, ProductId: number }
export type Session = { data: any, leaving: boolean?, lost: boolean?, player: any? }

-- Roblox's Enum.ProductPurchaseDecision, as the two answers this code ever gives
Receipts.GRANTED = "PurchaseGranted"
Receipts.NOT_YET = "NotProcessedYet"

Receipts.KEEP = 100 -- purchase ids remembered per player

-- Decides one receipt.
--   sessions: the loaded, locked data per player id (your own data layer)
--   grants:   product id -> function(data, player) that changes data and never yields
--   save:     function(session): boolean, true only when the write succeeded
function Receipts.Process(
	sessions: { [number]: Session },
	grants: { [number]: (any, any) -> () },
	save: (Session) -> boolean,
	receipt: Receipt
): string
	local grant = grants[receipt.ProductId]
	local session = sessions[receipt.PlayerId]
	-- no loaded, locked data on this server: do not confirm, Roblox asks again later
	if not grant or not session or not session.data or session.leaving or session.lost then
		return Receipts.NOT_YET
	end

	local data = session.data
	data.Receipts = data.Receipts or {}
	if not table.find(data.Receipts, receipt.PurchaseId) then
		grant(data, session.player)
		table.insert(data.Receipts, receipt.PurchaseId)
		if #data.Receipts > Receipts.KEEP then
			table.remove(data.Receipts, 1)
		end
	end

	-- save even when the id is already there: the earlier save may have failed
	if not save(session) then
		return Receipts.NOT_YET
	end
	return Receipts.GRANTED
end

return Receipts
