-- Run with Lune: lune run tests/receipts
local Receipts = require("../src/Receipts")

local function check(name: string, ok: boolean)
	if not ok then
		error("FAILED: " .. name)
	end
	print("ok  " .. name)
end

local function setup()
	local session = { data = { Coins = 0 }, player = {} }
	local saves, failing = 0, false
	local function save(): boolean
		saves += 1
		return not failing
	end
	local grants = {
		[7] = function(data: any)
			data.Coins += 100
		end,
	}
	return {
		session = session,
		sessions = { [1] = session },
		grants = grants,
		save = save,
		saves = function()
			return saves
		end,
		fail = function(value: boolean)
			failing = value
		end,
	}
end

local function receipt(id: string, product: number?, player: number?)
	return { PurchaseId = id, ProductId = product or 7, PlayerId = player or 1 }
end

do
	local t = setup()
	check("a new purchase is granted once and confirmed", Receipts.Process(t.sessions, t.grants, t.save, receipt("a")) == Receipts.GRANTED and t.session.data.Coins == 100)
	check("the same purchase id again does not grant twice", Receipts.Process(t.sessions, t.grants, t.save, receipt("a")) == Receipts.GRANTED and t.session.data.Coins == 100)
	check("it saved both times", t.saves() == 2)
	check("a different purchase id grants again", Receipts.Process(t.sessions, t.grants, t.save, receipt("b")) == Receipts.GRANTED and t.session.data.Coins == 200)
end

do
	local t = setup()
	t.fail(true)
	check("a failed save is not confirmed", Receipts.Process(t.sessions, t.grants, t.save, receipt("a")) == Receipts.NOT_YET)
	t.fail(false)
	check("Roblox asking again confirms without a second grant", Receipts.Process(t.sessions, t.grants, t.save, receipt("a")) == Receipts.GRANTED and t.session.data.Coins == 100)
end

do
	local t = setup()
	check("an unknown product is not confirmed", Receipts.Process(t.sessions, t.grants, t.save, receipt("a", 99)) == Receipts.NOT_YET)
	check("a player with no loaded data is not confirmed", Receipts.Process(t.sessions, t.grants, t.save, receipt("a", 7, 2)) == Receipts.NOT_YET)
	t.session.leaving = true
	check("a leaving player is not confirmed", Receipts.Process(t.sessions, t.grants, t.save, receipt("a")) == Receipts.NOT_YET)
	t.session.leaving, t.session.lost = false, true
	check("data whose lock was lost is not confirmed", Receipts.Process(t.sessions, t.grants, t.save, receipt("a")) == Receipts.NOT_YET)
	check("none of that granted anything or saved", t.session.data.Coins == 0 and t.saves() == 0)
end

do
	local t = setup()
	for i = 1, Receipts.KEEP + 20 do
		Receipts.Process(t.sessions, t.grants, t.save, receipt("p" .. i))
	end
	check("only the latest purchase ids are remembered", #t.session.data.Receipts == Receipts.KEEP and t.session.data.Receipts[1] == "p21")
end

print("all receipt tests passed")
