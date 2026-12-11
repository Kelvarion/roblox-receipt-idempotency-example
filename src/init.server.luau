--!strict
-- Wiring for a real game. Replace `sessions` and `save` with your own data layer: the point is that
-- the purchase id is stored INSIDE the same data you save, so the grant and the record are written together.

local MarketplaceService = game:GetService("MarketplaceService")

local Receipts = require(script:WaitForChild("Receipts"))

-- your data layer: loaded, locked data per player id, and a save that returns true on success
local sessions: { [number]: Receipts.Session } = {}
local function save(_session: Receipts.Session): boolean
	return true -- replace with your real save (UpdateAsync, ProfileStore, ...)
end

-- one entry per developer product: change data, never yield
local grants = {
	[0] = function(data: any, _player: any) -- replace 0 with your product id
		data.Coins = (data.Coins or 0) + 100
	end,
}

MarketplaceService.ProcessReceipt = function(receipt)
	local decision = Receipts.Process(sessions, grants, save, {
		PurchaseId = receipt.PurchaseId,
		PlayerId = receipt.PlayerId,
		ProductId = receipt.ProductId,
	})
	return if decision == Receipts.GRANTED
		then Enum.ProductPurchaseDecision.PurchaseGranted
		else Enum.ProductPurchaseDecision.NotProcessedYet
end
