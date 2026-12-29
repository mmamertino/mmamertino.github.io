-- Adds schema.org Article data to each post, built from the post's own front matter.
local function text(x) return x and pandoc.utils.stringify(x) or nil end

local function json_escape(s)
  return (s:gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', ' '))
end

function Meta(meta)
  local title, date = text(meta.title), text(meta.date)
  if not title or not date then return meta end
  local fields = {
    '"@context": "https://schema.org"',
    '"@type": "Article"',
    '"headline": "' .. json_escape(title) .. '"',
    '"datePublished": "' .. json_escape(date) .. '"',
    '"author": { "@type": "Person", "name": "Mariano Mamertino" }',
  }
  local desc = text(meta.description)
  if desc then table.insert(fields, '"description": "' .. json_escape(desc) .. '"') end
  local block = pandoc.RawBlock('html',
    '<script type="application/ld+json">{ ' .. table.concat(fields, ', ') .. ' }</script>')
  local includes = meta['header-includes']
  if includes == nil then
    includes = pandoc.MetaList({})
  elseif includes.t ~= 'MetaList' then
    includes = pandoc.MetaList({ includes })
  end
  table.insert(includes, pandoc.MetaBlocks({ block }))
  meta['header-includes'] = includes
  return meta
end
