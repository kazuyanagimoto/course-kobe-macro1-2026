-- Figures at their natural size.
--
-- The CeTZ figures (static/cetz/lib.typ) and the R figures (the theme in each
-- chapter's setup chunk) set their text at the size the reader should see, so
-- the notes must not scale them. This filter gives each such SVG the width
-- that shows it at scale 1 in the PDF: its natural width over the text width
-- of the jsbook page. The HTML uses the same percentage, so every figure
-- shares one scale there too. A figure is made larger where it is drawn (the
-- canvas `length` of a CeTZ figure, `fig-width` of an R chunk), not here, and
-- a `width` in the source is overridden.
--
-- Handled images:
--   static/cetz/*.svg                  CeTZ figures
--   <chapter>_files/figure-*/*.svg     R figures from knitr (both formats)

local TEXT_WIDTH_PT = 450 -- js package, A4 at 10pt

local function natural_width(src)
  local dir = quarto.project.directory or "."
  local path = src:gsub("^/", "")
  local f = io.open(pandoc.path.join({ dir, path }), "r")
  if f == nil then
    -- knitr figures are relative to the document, which is in the project
    -- root for this book; also try the path as given.
    f = io.open(path, "r")
  end
  if f == nil then
    return nil
  end
  local head = f:read(1000)
  f:close()
  return tonumber(head:match("<svg[^>]-%swidth=[\"']([%d.]+)pt[\"']"))
end

local function is_handled(src)
  return src:match("^/?static/cetz/[^/]+%.svg$")
    or src:match("_files/figure%-[%w]+/[^/]+%.svg$")
end

function Image(el)
  if not is_handled(el.src) then
    return nil
  end
  local width = natural_width(el.src)
  if width == nil then
    quarto.log.warning("figure-width: no width in pt in " .. el.src)
    return nil
  end
  el.attributes.width = string.format("%.1f%%", 100 * width / TEXT_WIDTH_PT)
  -- knitr also writes a height in px for the HTML; keep the aspect ratio.
  el.attributes.height = nil
  return el
end
