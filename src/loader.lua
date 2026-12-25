local BASE_URL = "https://raw.githubusercontent.com/gian-oli/Ollies/develop/src/"

local cache = {}
local loading = {}

local function fetchModule(relativePath)
	local cleanPath = relativePath:gsub("^/+", "")
	local url = BASE_URL .. cleanPath

	local source = game:HttpGet(url)
	local chunk, compileErr = loadstring(source, "@" .. cleanPath)
	if not chunk then
		error(string.format("[Ollies Loader] Compile error in %s: %s", cleanPath, tostring(compileErr)), 2)
	end

	return chunk
end

local function loadModule(relativePath)
	local cleanPath = relativePath:gsub("^/+", "")

	if cache[cleanPath] ~= nil then
		return cache[cleanPath]
	end

	if loading[cleanPath] then
		error(string.format("[Ollies Loader] Circular dependency detected: %s", cleanPath), 2)
	end

	loading[cleanPath] = true

	local ok, result = pcall(function()
		local chunk = fetchModule(cleanPath)
		return chunk()
	end)

	loading[cleanPath] = nil

	if not ok then
		error(string.format("[Ollies Loader] Failed loading %s: %s", cleanPath, tostring(result)), 2)
	end

	cache[cleanPath] = result
	return result
end

local env = (getgenv and getgenv()) or _G
env.OlliesRequire = loadModule

loadModule("main.lua")
