-- Upload automatica di PageToGitHub il 2027-01-01T19:39:59+01:00
-- Questo codice proviene da Modulo:wikitrek-FunzioniGeneriche
-- Keyword: wikitrek
local p = {} --p stands for package

function p.EsempioTemplate(frame)
    local SubPageName
    local SubPageTitle
    local Title
    local Content
    local pre = mw.html.create('pre')
    local DoubleLF = string.char(10) .. string.char(10)

    if not frame.args[1] then
        SubPageName='Esempio'
    else
        SubPageName=frame.args[1]
    end

    Title =  mw.title.getCurrentTitle()
    SubPageTitle = mw.title.makeTitle(Title.namespace, Title.text .. '/' .. SubPageName)

    local Intro = 'Questo esempio è automaticamente generato tramite script LUA a partire dal codice di esempio presente in <code>[[' .. SubPageTitle.prefixedText .. ']]</code>'
    local CodeString = '=== Il codice ==='
    local ReturnString = '=== restituisce ==='

	Content = SubPageTitle:getContent()
	
	if not Content then
		return "La pagina <code>[[" .. SubPageTitle.prefixedText .. "]]</code> non esiste: non è possibile estrarre il testo e generare l'esempio"
	else
		pre
			:css( 'width', '65%' )
			:wikitext(mw.text.nowiki(Content))
    	return  Intro .. DoubleLF .. CodeString .. DoubleLF .. tostring(pre) .. DoubleLF  .. ReturnString .. DoubleLF .. frame:expandTemplate{ title = SubPageTitle }
    end
end
function p.EsempioBreve(frame)
	--<code><nowiki>{{DTItem|Q11}}</nowiki></code> → {{DTItem|Q11}}
	local ExampleText
	
	if frame.args[1] == nil then
        Return "Error"
    else
        ExampleText=frame.args[1]
    end

	return "<code><nowiki>" .. mw.text.nowiki(ExampleText) .. "</nowiki></code> → " .. frame:expandTemplate{ title = ExampleText }
end
function p.TableFromArray(AllRows)
	local Table = mw.html.create('table')
	local First
	local Tr
	local Cell
	
	for _, Row in pairs(AllRows) do
		Tr = mw.html.create('tr')
		First = true
		for _, Field in pairs(Row) do
			if First then
				First = false
				Cell = mw.html.create('th')
				if (type(Field) == "table") then
					Cell
						:attr('id', Field[1])
						:attr('title', Field[1])
						:wikitext(Field[2]..":")
				else
					Cell
						:wikitext(Field)
				end
			else
				Cell = mw.html.create('td')
				if #Field > 1 then
					List = mw.html.create('ul')
					for _, Item in pairs(Field) do
						LI = mw.html.create('li')
						LI:wikitext(Item)
						List:node(LI)
					end
					Cell:node(List)
				else
					if type(Field[1]) == "table" then
						Cell
							:wikitext(Field[1][1])
					else
						Cell
							:wikitext(Field[1])
					end
				end
			end
			
			Tr:node(Cell)
		end
		Table:node(Tr)
	end
	
	--[==[if mw.wikibase.getEntity() then
		Text = "Modifica i dati nella [[:datatrek:Item:" .. mw.wikibase.getEntityIdForCurrentPage() .. "|pagina della entità]] su ''DataTrek''"
	else
		Text = "Impossibile trovare l'entità collegata"
	end
	
	Table
	   :css('font-size', 'smaller')
       :css('text-align', 'right')
       :css('margin', '1px')
       ]==]
    --return tostring(Table)
    return Table
end
	
function p.NoWiki(frame)
    return mw.text.nowiki(frame.args[1])
end
--- Returns the color to use in CSS for the text depending on the luminance
-- of the background
-- @param BackColor The hex code of the background color
-- @return name of the color
function p.TextColor(frame)
	local hex = string.sub(frame.args[1], 2)
	local R, G, B
	local L
	
    if hex:len() == 3 then
      --return (tonumber("0x"..hex:sub(1,1))*17)/255, (tonumber("0x"..hex:sub(2,2))*17)/255, (tonumber("0x"..hex:sub(3,3))*17)/255
      R = tonumber("0x"..hex:sub(1,1))*17/255
      G = tonumber("0x"..hex:sub(2,2))*17/255
      B = tonumber("0x"..hex:sub(3,3))*17/255
    else
    	R = tonumber("0x"..hex:sub(1,2))/255
    	G = tonumber("0x"..hex:sub(3,4))/255
    	B = tonumber("0x"..hex:sub(5,6))/255
    end
    
    L = (R * 0.299 + G * 0.587 + B * 0.114) --/ 256
    if L < 0.6 then --0.5 then
    	return "white"
    else
    	return "black"
    end
		
end
--- Test function for array manipulation
-- 
-- @param frame The interface to the parameters passed to {{#invoke:}}
-- @return Processed string
function p.TestArray(frame)
	local TestGroups = {"A", "B", "C", "B", "C"}
	local TestValues = {"Alpha", "Beta"}
	local FinalArray = {}
	local FinalString = ""
	
	for _, Group in pairs(TestGroups) do
		for _, Value in pairs(TestValues) do
			if FinalArray[Group] == nil then
				FinalArray[Group] = {}
			end
			
			table.insert(FinalArray[Group], Value)
		end
	end
	
	for ID, Group in pairs(FinalArray) do
		FinalString = FinalString .. "* " .. ID .. ": " .. table.concat(Group, ", ") .. string.char(10)
	end
	
	--return FinalArray["A"][1]
	return FinalString
end
function p.TestArray2(frame)
	local FinalArray = {}
	local FinalString = ""
	--local Actor = "Annie Wersching"
	local Actor = "Emily Coutts"
	local QueryResult = mw.smw.getQueryResult('[[Interprete::' .. Actor .. ']]|?' .. Actor .. '|sort=Numero di produzione|order=asc')
	
	if QueryResult == nil then
        return "''Nessun risultato''"
    end

    if type(QueryResult) == "table" then
    	for k, v in pairs(QueryResult.results) do
        	-- v.fulltext						represents EPISODE
        	-- v.printouts[Actor][1].fulltext	represents CHARACTER
        	local Episode = v.fulltext
        	local Character
        	
        	if v.printouts[Actor][1] == nil then
        		Character = "''Senza pagina''"
        	else
        		--[==[
        		Character = v.printouts[Actor][1].fulltext
        		if FinalArray[Character] == nil then
        			FinalArray[Character] = {}
        		end
				table.insert(FinalArray[Character], Episode)
				]==]
				for _, CurrChar in pairs(v.printouts[Actor]) do
					Character = CurrChar.fulltext
					if FinalArray[Character] == nil then
						FinalArray[Character] = {}
					end
    				table.insert(FinalArray[Character], Episode)
				end
        	end
        	
    	end
    else
    	return "''Il risultato non è una TABLE''"
    end
	
	for ID, Group in pairs(FinalArray) do
		FinalString = FinalString .. "* [[" .. ID .. "]]: [[" .. table.concat(Group, "]], [[") .. "]]" .. string.char(10)
	end
	
	return FinalString
end
--- Test function for spaces identifiaction
-- using regex
-- @param frame The interface to the parameters passed to {{#invoke:}}
-- @return Processed string
function p.TestSpaces(frame)
	local TestString = "Seven of Nine"
	local Match = string.match(TestString, "[^%s]+$")
	return Match .. " - " .. string.upper(string.sub(Match, 1, 1))
end
--- Extract the name of a ship from its full designation
--
-- @param frame The interface to the parameters passed to {{#invoke:}}
-- @return Bare name of the ship
function p.ShipName(frame)
	local FullName = frame.args[1]
	
	return p.ShipNameCore(FullName)
end
-- Fleet prefixes, written as Lua patterns (hence the % before each dot in "S.S.").
-- They are removed ONLY at the start of the title. To handle a new fleet, add it here.
local SHIP_PREFIXES = { "USS", "ISS", "IKS", "IRW", "ECS", "HMS", "SS", "S%.S%." }

-- Designations to be removed from the end of the title.
-- Each pattern ends with $ (matches at the end only) and starts with %s+ (requires a
-- leading space): a title made of the registry alone, like "NCC-45505", stays untouched.
local SHIP_SUFFIXES = {
	"%s+%u%u%u?%-%d[%u%d%-]*$", -- registry: 2-3 capitals, hyphen, digits (NCC-1701-D, NX-01)
	"%s+NDT%s+%d+$",            -- registry written as two words: NDT 50863
	"%s+n%.%s*%d+$",            -- numbering: n.4, n.05
}

--- Extract the name of a ship from its full designation
-- Removes only the elements it recognises (trailing brackets, prefix, registry, number):
-- everything else is part of the name and is preserved.
-- Ships from all timelines are deliberately grouped under the same name.
--
-- @param designation The full designation to process
-- @return Bare name of the ship (empty string if no designation is given)
function p.ShipNameCore(designation)
	-- Guard: with no designation (e.g. an item lacking an Italian label)
	-- return an empty string instead of raising an error
	if not designation then
		return ""
	end

	-- 1. Remove italics, both wiki ('') and HTML (<i>, </i>)
	local name = designation:gsub("''", ""):gsub("</?i>", "")
	-- ... and leading/trailing spaces
	name = name:match("^%s*(.-)%s*$")

	-- 2. Remove trailing brackets, whatever they contain: (senza nome 1),
	--    (reboot), (specchio), (asromu1)... %b() matches a balanced pair of brackets.
	--    The loop handles two or more consecutive groups.
	local count
	repeat
		name, count = name:gsub("%s+%b()$", "")
	until count == 0

	-- 3. Remove the fleet prefix, at most one
	for _, prefix in ipairs(SHIP_PREFIXES) do
		name, count = name:gsub("^" .. prefix .. "%s+", "")
		if count > 0 then
			break
		end
	end

	-- 4. Remove trailing registries and numbering.
	--    The parentheses around gsub discard its second return value (the count)
	for _, suffix in ipairs(SHIP_SUFFIXES) do
		name = (name:gsub(suffix, ""))
	end

	-- 5. "Pod 1" case: a SINGLE word followed by a number.
	--    "Shuttle tipo 6" has more words, so it does not match and stays unchanged
	return name:match("^(%S+)%s+%d+$") or name
end
--- Test function to check properties sorting
-- 
-- @param frame The interface to the parameters passed to {{#invoke:}}
-- @return Comma-separated list of properties
function p.SortedPropertiesList(frame)
	local AllP
	Item = mw.wikibase.getEntity('Q11160')
	AllP = mw.wikibase.orderProperties(Item:getProperties())
	
	return table.concat(AllP, ",")
end

-- Properties where ONE list item, or a whole value, can legitimately name SEVERAL
-- people (co-authors, co-composers, co-directors): EVERY link is a value.
-- Every other property keeps only the FIRST link of each item, because the further
-- links are remarks (episodes, places, people) and not values.
local EveryLinkProperties = {
	["Autore"] = true,
	["Storia di"] = true,
	["Sceneggiatura di"] = true,
	["Screenplay"] = true,    -- film screenplays
	["Regista"] = true,       -- episodes with two directors
	["Compositore"] = true,   -- episodes with two composers
}

--- Extract the values contained in a parameter of an "old"-style template
-- Accepts an HTML list, one or more wikilinks, or plain text.
--  * with wikilinks: the first link target of each list item is a value,
--    or every target for the properties in EveryLinkProperties
--  * without wikilinks: each list item (or the whole text) is a value
--
-- @param PropName Name of the property
-- @param ParaString Raw value of the template parameter
-- @return Table (array) of values
function p.ParameterValues(PropName, ParaString)
	local Values = {}

	-- Without a list, add dummy tags so that one process serves all cases
	if string.find(ParaString, "<li>") == nil then
		ParaString = "<li>" .. ParaString .. "</li>"
	end
	-- Decided on the original text, before any cleaning
	local HasLinks = string.find(ParaString, "%[%[") ~= nil

	-- Assignment is written like:
	-- [[Timeline 2267|2267]] <i>[[USS Enterprise NCC-1701|USS Enterprise]]</i>
	-- so remove italic tags and the links to the Timeline
	if PropName == "Assegnazione" then
		ParaString = string.gsub(ParaString, "<i>", "")
		ParaString = string.gsub(ParaString, "</i>", "")
		ParaString = string.gsub(ParaString, "%[%[Timeline.-%]%]", "")
	end

	if HasLinks and EveryLinkProperties[PropName] then
		-- All the links of the whole value
		for Link in string.gmatch(ParaString, "%[%[(.-)%]%]") do
			-- [[Page|shown text]] gives "Page". The parentheses drop
			-- the second result of gsub (the number of replacements)
			local Target = (string.gsub(Link, "|.*", ""))
			-- Images (flags, icons) are decoration, not values
			if not (Target:match("^%s*[Ff]ile:") or Target:match("^%s*[Ii]mmagine:")) then
				table.insert(Values, Target)
			end
		end
	else
		-- Unchanged behaviour: first link of each item, or the item itself
		local Pattern = HasLinks and "<li>.-%[%[(.-)%]%].-</li>" or "<li>(.-)</li>"
		for Item in string.gmatch(ParaString, Pattern) do
			table.insert(Values, (string.gsub(Item, "|.*", "")))
		end
	end

	return Values
end

--- Store in SMW the values of a parameter of an "old"-style template
-- Usage: {{#invoke:FunzioniGeneriche|ParameterToSemantic|Property|{{{Parameter}}} }}
--
-- @param frame The interface to the parameters passed to {{#invoke:}}
function p.ParameterToSemantic(frame)
	local Separator = ";"
	local PropName = frame.args[1]
	local ParaString = frame.args[2]

	-- Nothing to store if the call is incomplete
	if PropName == nil or ParaString == nil then
		return
	end

	local Values = p.ParameterValues(PropName, ParaString)
	mw.smw.set(PropName .. " = " .. table.concat(Values, Separator) .. "|+sep=" .. Separator)
end

--- OLD simpler original version
-- Process the value assigned to "EpisodioPersonaggi" of the "old-style"
-- template (pre-DataTrek) to sanitize it and pass it as clean value to
-- SMW property using the #set function
--
-- @param frame The interface to the parameters passed to {{#invoke:}}
-- No return @return Sanitized string representing one or more property values
function p.PerformersToSemanticOriginal(frame)
	local InputString
	local Character
	local Performer
	local Pattern = "%*.-%[%[(.-)%]%].-:%s?%[%[(.-)%]%]"

	--InputString = "* [[Vina]]: [[Melissa George]]* [[Spock]]: [[Ethan Peck]]* [[Leland]]: [[Alan van Sprang]]* [[Nhan]]: [[Rachael Ancheril]]* Un [[Talosiani|Talosiano]]: [[Dee Pelletier]]* Il ''Keeper'' [[Talosiani|Talosiano]]: [[Rob Brownstein]]* Lt. Cmdr. [[Airiam]]: [[Hannah Cheesman]]* Lt. [[Keyla Detmer]]: [[Emily Coutts]]* [[Talosiani|Talosiano]] n.3: [[Nicole Dickinson]]"
	InputString = frame.args[1]
	
	--_, _, Character, Performer = string.find(InputString, Pattern)
	
	for Character, Performer in string.gmatch(InputString, Pattern) do  
		Character = string.gsub(Character, "|.*","")
		--print("Character: " .. Character, "Performer: " .. Performer)
		mw.smw.set("Personaggio=" .. Character)
		mw.smw.set("Interprete=" .. Performer)
		mw.smw.set(Performer .. " = " .. Character)
	end
end
--- NEW improved version 
-- Process the values assigned to "EpisodioPersonaggi" parameter of the
-- "old-style" template (pre-DataTrek) to sanitize it and pass it
-- as clean value to SMW property using the #set function
--
-- @param frame The interface to the parameters passed to {{#invoke:}}
-- No return @return Sanitized string representing one or more property values
function p.PerformersToSemantic(frame)
	local InputString
	local Pattern

	InputString = frame.args[1] .. "\n"
	
	for FullRow in string.gmatch(InputString, "%*.-\n") do
		local Character
		local Performer
		
		--Remove italic
		FullRow = string.gsub(FullRow, "<i>", "")
    	FullRow = string.gsub(FullRow, "</i>", "")
		--print (FullRow)
		local CountLiks = select(2, string.gsub(FullRow, "%[%[", ""))
		--print (CountLiks)
		if string.find(FullRow, ":") == nil then
			--Character only, unknown performer
			Pattern = "%*.-%[%[(.-)%]%].-"
			_, _, Character = string.find(FullRow, Pattern)
			Performer = "Interprete non accreditato"
		else
			if CountLiks == 2 then
				--Two links in the string, process both
				--print("Two links")
				Pattern = "%*.-%[%[(.-)%]%].-:%s?%[%[(.-)%]%]"      
			elseif CountLiks == 1 then
				--Character is not a linked entity
				--print("One link")
				Pattern = "%*%s?(.-)%s?:%s?%[%[(.-)%]%]"
			else
				--error no links on either side
	    		Pattern = "%*%s?(.-)%s?:%s?(.-)%s?\n"
			end
			_, _, Character, Performer = string.find(FullRow, Pattern)
		end
		Character = string.gsub(Character, "|.*","")
		--print("          Character: " .. Character, "Performer: " .. Performer)
		--print(string.rep("-",100))
		mw.smw.set("Personaggio=" .. Character)
		mw.smw.set("Interprete=" .. Performer)
		-- Qui il nome dell'interprete diventa il NOME di una proprietà: SMW non
		-- accetta i punti (li legge come "catena di proprietà"), quindi vanno
		-- rimossi, come fa ActorPropertyName in Modulo:DTEpisodio.
		-- La regola è ripetuta qui, senza richiamare quel modulo, per evitare
		-- il rischio di una dipendenza circolare tra i moduli.
		-- Le parentesi esterne scartano il secondo valore restituito da gsub.
		local PropertyName = (string.gsub(Performer, "%.", ""))
		mw.smw.set(PropertyName .. " = " .. Character)
	end
end
function p.ParameterToSemanticTest(frame)
	local Separator = ";"
	local SepDeclaration = "|+sep=" .. Separator
	local TestString = "<ul><li>[[Michael Perricone]]</li><li>[[Greg Elliot]]</li></ul>"
	local FinalArray = {}
	
	for Item in string.gmatch(TestString, "<li>(.-)</li>") do
		table.insert(FinalArray, Item)
	end
	return mw.text.nowiki(table.concat(FinalArray, Separator) .. SepDeclaration)
end
--- Check if a file is SVG and validate it
-- 
-- @param frame The interface to the parameters passed to {{#invoke:}}
-- @return Processed string
function p.SVGValidate(frame)
	local ValidateURI = "http://validator.w3.org/check?uri="
	local FileTitle
	local MediaURI

	FileTitle =  mw.title.getCurrentTitle()	
	if string.lower(string.sub(FileTitle.fullText, -4)) == ".svg" then
		--file is Scalable Vector Graphics
		MediaURI = frame:callParserFunction('filepath:' .. string.sub(FileTitle.fullText, 6))
		--return FileTitle.fullText .. "<br />" .. FileTitle:fullUrl() .. "<br />" .. FileTitle:localUrl() .. "<br />" .. FileTitle:canonicalUrl() .. "<br />" .. MediaURI
		return "\n== Validazione ==\n" .. "[[File:Valid SVG 1.1.svg|88px|link=" ..  ValidateURI .. mw.uri.encode(MediaURI, "PATH") .. "]]"
	else
		return nil
	end
end
--- Turn a piece of wikitext into the plain words a reader sees.
-- [[Page|shown]] gives "shown" and [[Page]] gives "Page". Tags, italics and
-- images are removed, and runs of spaces become one space.
--
-- @param Text Wikitext
-- @return Plain text, trimmed
function p.PlainText(Text)
	-- Footnotes and similar reach Lua as "strip markers": drop them
	Text = string.gsub(Text, "\127[^\127]*\127", "")

	-- Replace every [[...]] with what it shows
	Text = string.gsub(Text, "%[%[(.-)%]%]", function(Link)
		-- Images (flags, icons) show no words
		if Link:match("^%s*[Ff]ile:") or Link:match("^%s*[Ii]mmagine:") then
			return ""
		end
		-- With a label, keep the label (the text after the last "|")
		local Label = Link:match("|([^|]*)$")
		if Label and Label ~= "" then
			return Label
		end
		-- Without a label, keep the page name, minus "|", ":" and "Category:"
		-- (the outer brackets discard gsub's second result, the match count)
		local Target = (Link:gsub("|.*", ""):gsub("^%s*:", ""))
		return (Target:gsub("^Category:", ""):gsub("^Categoria:", ""))
	end)

	-- A line break separates words; other tags (<i>, <b>...) do not
	Text = string.gsub(Text, "<br%s*/?>", " ")
	Text = string.gsub(Text, "<[^<>]->", "")
	-- Remove wiki italics and bold ('' and '''); a single apostrophe stays
	Text = string.gsub(Text, "''+", "")
	-- Tidy up the spacing
	Text = string.gsub(Text, "&nbsp;", " ")
	Text = string.gsub(Text, "%s+", " ")
	return (Text:match("^%s*(.-)%s*$"))
end

--- Plain-text values of a parameter: one per HTML list item, or a single one.
--
-- @param ParaString Raw value of the template parameter
-- @return Array of non-empty strings
function p.PlainTextList(ParaString)
	local Values = {}
	-- Without a list, add dummy tags so that one process serves all cases
	if string.find(ParaString, "<li>") == nil then
		ParaString = "<li>" .. ParaString .. "</li>"
	end
	for Item in string.gmatch(ParaString, "<li>(.-)</li>") do
		local Value = p.PlainText(Item)
		if Value ~= "" then
			table.insert(Values, Value)
		end
	end
	return Values
end

--- Store in SMW the words of a free-text parameter, without link markup.
-- Usage: {{#invoke:FunzioniGeneriche|TextToSemantic|Property|{{{Parameter}}} }}
--
-- @param frame The interface to the parameters passed to {{#invoke:}}
function p.TextToSemantic(frame)
	local PropName = frame.args[1]
	local ParaString = frame.args[2]

	-- Nothing to store if the call is incomplete
	if PropName == nil or ParaString == nil then
		return
	end

	-- One call per value: no separator is needed, so ";" in the text is safe
	for _, Value in ipairs(p.PlainTextList(ParaString)) do
		mw.smw.set(PropName .. " = " .. Value)
	end
end
--- Dates found in a free-text parameter, written as yyyy-mm-dd.
-- Reads dates written day first (dd.mm.yyyy or dd/mm/yyyy) from a single value
-- or from each item of an HTML list, ignoring the words around them.
--
-- @param ParaString Raw value of the template parameter
-- @return Array of strings; an item without a full date is returned as text
function p.DateList(ParaString)
	local Dates = {}
	-- One item per list entry, already free of links, tags and italics
	for _, Item in ipairs(p.PlainTextList(ParaString)) do
		local Found = false
		-- An item can hold more than one date: take them all
		for Day, Month, Year in string.gmatch(Item, "(%d%d?)[./](%d%d?)[./](%d%d%d%d)") do
			-- Year-month-day cannot be read the wrong way round
			table.insert(Dates, string.format("%s-%02d-%02d",
				Year, tonumber(Month), tonumber(Day)))
			Found = true
		end
		-- No full date (for example only a month and a year): keep the text
		-- as it is, so that SMW either reads it or reports it as an error
		if not Found then
			table.insert(Dates, Item)
		end
	end
	return Dates
end

--- Store in SMW every date found in a free-text parameter.
-- Usage: {{#invoke:FunzioniGeneriche|DatesToSemantic|Property|{{{Parameter}}} }}
--
-- @param frame The interface to the parameters passed to {{#invoke:}}
function p.DatesToSemantic(frame)
	local PropName = frame.args[1]
	local ParaString = frame.args[2]

	-- Nothing to store if the call is incomplete
	if PropName == nil or ParaString == nil then
		return
	end

	-- One call per date
	for _, Value in ipairs(p.DateList(ParaString)) do
		mw.smw.set(PropName .. " = " .. Value)
	end
end
--- Store in SMW only the number found in a free-text parameter.
-- For numeric properties whose template field also holds remarks, such as
-- "1 (Praxis)" or "Almeno 4". The infobox still shows the full text;
-- SMW gets the FIRST whole number ("Almeno 4" is stored as 4).
-- It reads whole numbers only: do not use it for decimals ("0,86 g").
-- Usage: {{#invoke:FunzioniGeneriche|NumberToSemantic|Property|{{{Parameter}}} }}
--
-- @param frame The interface to the parameters passed to {{#invoke:}}
function p.NumberToSemantic(frame)
	local PropName = frame.args[1]
	local ParaString = frame.args[2]

	-- Nothing to store if the call is incomplete
	if PropName == nil or ParaString == nil then
		return
	end

	-- Remove links, tags and italics first, so that digits hidden in
	-- markup (for example in a link target) are not picked up
	local Text = p.PlainText(ParaString)
	-- "%d+" is the first run of digits. Without any digit, pass the text
	-- unchanged, so that SMW still reports it as an error
	local Number = string.match(Text, "%d+") or Text
	mw.smw.set(PropName .. " = " .. Number)
end
--- Store in SMW a measurement written for readers, such as "0,95 <i>g</i>".
-- For properties of type Quantity. The markup is removed and the decimal
-- comma becomes a dot, giving "0.95 g". The infobox keeps the original text.
-- The unit must be declared on the property page.
-- Do not use it where a comma separates thousands ("1,000" would become 1.000).
-- Usage: {{#invoke:FunzioniGeneriche|QuantityToSemantic|Property|{{{Parameter}}} }}
--
-- @param frame The interface to the parameters passed to {{#invoke:}}
function p.QuantityToSemantic(frame)
	local PropName = frame.args[1]
	local ParaString = frame.args[2]

	-- Nothing to store if the call is incomplete
	if PropName == nil or ParaString == nil then
		return
	end

	-- Remove links, tags and italics
	local Text = p.PlainText(ParaString)
	-- Replace a comma ONLY when it stands between two digits; %1 and %2
	-- put those digits back. The outer brackets drop gsub's match count
	Text = (string.gsub(Text, "(%d),(%d)", "%1.%2"))
	mw.smw.set(PropName .. " = " .. Text)
end
return p