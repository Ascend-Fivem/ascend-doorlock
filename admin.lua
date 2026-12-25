-- Doors that were added, changed or removed in the admin panel.
-- They are kept in saves/doors.json and win over what the config files say.

local FILE <const> = './saves/doors.json'
local resourceName = GetCurrentResourceName()

local changed = {}
local removed = {}
local lockedOnStart = {}

-- Functions

---JSON has no vectors, so they are stored as { x, y, z }
local function toJson(value)
	if type(value) == 'vector3' then return { x = value.x, y = value.y, z = value.z } end
	if type(value) ~= 'table' then return value end

	local copy = {}
	for key, entry in pairs(value) do
		copy[key] = toJson(entry)
	end
	return copy
end

local function fromJson(value)
	if type(value) ~= 'table' then return value end
	if value.x and value.y and value.z then return vector3(value.x + 0.0, value.y + 0.0, value.z + 0.0) end

	local copy = {}
	for key, entry in pairs(value) do
		copy[key] = fromJson(entry)
	end
	return copy
end

local function loadDoors()
	local file = LoadResourceFile(resourceName, FILE)
	if not file then return end

	local saved = json.decode(file)
	if not saved then
		return print('^1saves/doors.json cannot be read, so doors changed in the admin panel are missing. Fix or delete the file.^0')
	end

	for _, entry in ipairs(saved.doors) do
		Config.DoorList[entry.id] = fromJson(entry.door)
		changed[entry.id] = true
	end

	for _, id in ipairs(saved.removed) do
		Config.DoorList[id] = nil
		removed[id] = true
	end
end

---@return boolean saved
local function saveDoors()
	local saved = { doors = {}, removed = {} }

	for id in pairs(changed) do
		local door = toJson(Config.DoorList[id])
		door.locked = lockedOnStart[id]
		saved.doors[#saved.doors + 1] = { id = id, door = door }
	end

	for id in pairs(removed) do
		saved.removed[#saved.removed + 1] = id
	end

	return SaveResourceFile(resourceName, FILE, json.encode(saved), -1)
end

-- Exports

---@return { id: string|number, door: table, lockedOnStart: boolean }[]
exports('GetDoors', function()
	local list = {}
	for id, door in pairs(Config.DoorList) do
		local locked = lockedOnStart[id]
		if locked == nil then locked = door.locked end -- made with /newdoor since the last restart

		list[#list + 1] = { id = id, door = door, lockedOnStart = locked or false }
	end
	return list
end)

---Adds a door, or replaces the one with this id. Does not check who is asking.
---@param id string|number
---@param door table same format as Config.DoorList
---@return boolean saved false when it works now but could not be written to disk
exports('SaveDoor', function(id, door)
	local current = Config.DoorList[id]
	lockedOnStart[id] = door.locked or false
	if current then door.locked = current.locked end -- only the state after a restart changes

	Config.DoorList[id] = door
	changed[id] = true
	removed[id] = nil

	TriggerClientEvent('ascend-doorlock:client:doorChanged', -1, id, door)
	return saveDoors()
end)

---Removes a door. Does not check who is asking.
---@param id string|number
---@return boolean saved false when it is gone now but could not be written to disk
exports('RemoveDoor', function(id)
	Config.DoorList[id] = nil
	changed[id] = nil
	removed[id] = true

	TriggerClientEvent('ascend-doorlock:client:doorChanged', -1, id, nil)
	return saveDoors()
end)

-- Start

loadDoors()

for id, door in pairs(Config.DoorList) do
	lockedOnStart[id] = door.locked or false
end
