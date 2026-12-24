-- Object data: values in the code that become what the World Editor's Object Editor holds.

inner.objects = {} -- the tool writes the map's object data from it

-- `fixed` names the fields that need the map opened again when they change, if not all do.
local function kind(name: string): any
  return function(value: any, fixed: {string}?): any
    if inner.playing() then
      error("object data belongs in another file of code/: a map has its data before it plays", 2)
    end
    local id = type(value) == "table" and value.id
    if type(id) ~= "string" then error(`object.{name} needs data with an id, a text`, 0) end
    inner.objects[#inner.objects + 1] = { kind = name, value = value, fixed = fixed }
    return value
  end
end

---Object data for the map: `object.unit { id = "h000", from = "hfoo", name = "Guard" }`.
object = {
  unit = kind("unit"), item = kind("item"), ability = kind("ability"), buff = kind("buff"),
  upgrade = kind("upgrade"), destructable = kind("destructable"), doodad = kind("doodad"),

  -- What the open map holds under an id. That is older than the code once a file was saved.
  open = function(id: string): any
    if inner.opened then return inner.opened[id] end
    for _, o in ipairs(inner.objects) do if o.value.id == id then return o.value end end
    return nil
  end,
} :: {
  unit: (UnitData, {string}?) -> UnitType, item: (ItemData, {string}?) -> ItemType,
  ability: (AbilityData, {string}?) -> AbilityType, buff: (BuffData, {string}?) -> BuffType,
  upgrade: (UpgradeData, {string}?) -> UpgradeType, doodad: (DoodadData, {string}?) -> DoodadType,
  destructable: (DestructableData, {string}?) -> DestructableType, open: (string) -> any,
}

---Whether this is the finished map, and not one that `mw` has opened to work on.
finished = inner.finished :: boolean
