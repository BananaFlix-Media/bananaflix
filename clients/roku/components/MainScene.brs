sub init()
    m.setupGroup = m.top.findNode("setupGroup")
    m.browseGroup = m.top.findNode("browseGroup")
    m.rows = m.top.findNode("rows")
    m.status = m.top.findNode("status")
    m.video = m.top.findNode("video")
    m.host = RegRead("bananaflix_host", "host")
    m.token = RegRead("bananaflix_token", "token")
    m.mode = "browse"
    m.top.findNode("setupBtn").observeField("buttonSelected", "onSetup")
    m.rows.observeField("itemSelected", "onItemSelected")
    if m.host = "" then
        showSetup()
    else
        loadHome()
    end if
end sub

sub showSetup()
    m.setupGroup.visible = true
    m.browseGroup.visible = false
    m.top.findNode("setupBtn").setFocus(true)
end sub

sub onSetup()
    m.status.text = ""
    kb = CreateObject("roSGNode", "Keyboard")
    kb.text = m.host
    kb.observeField("text", "onKeyboardText")
    kb.observeField("close", "onKeyboardClose")
    m.top.appendChild(kb)
    kb.setFocus(true)
    m.keyboard = kb
end sub

sub onKeyboardText()
    m.pendingHost = m.keyboard.text
end sub

sub onKeyboardClose()
    if m.keyboard = invalid then return
    if m.pendingHost <> invalid and m.pendingHost <> "" then
        m.host = normalizeHost(m.pendingHost)
        RegWrite("bananaflix_host", m.host)
        loadHome()
    end if
    m.keyboard.visible = false
    m.keyboard = invalid
end sub

function normalizeHost(raw as string) as string
    h = raw.Trim()
    if h.Left(7) = "http://" or h.Left(8) = "https://" then return h
    return "http://" + h
end function

sub setStatus(msg as string)
    m.status.text = msg
end sub

sub loadHome()
    m.status.text = "Connecting…"
    meta = apiGet("/api/v1/meta")
    if meta = invalid then
        m.status.text = "Could not reach the host. Press OK to edit the address."
        showSetup()
        return
    end if
    library = apiGet("/api/v1/library")
    home = apiGet("/api/v1/catalog/home")
    rows = CreateObject("roSGNode", "ContentNode")
    addRows(rows, "Library", library)
    addRows(rows, "Home", home)
    searchRow = rows.CreateChild("ContentNode")
    searchRow.title = "Search"
    item = searchRow.CreateChild("ContentNode")
    item.title = "Search the catalogue"
    item.stream_url = ""
    item.search = true
    m.rows.content = rows
    m.setupGroup.visible = false
    m.browseGroup.visible = true
    m.rows.setFocus(true)
    m.status.text = ""
end sub

sub addRows(parent as object, title as string, value as dynamic)
    if value = invalid then return
    items = value
    if value.items <> invalid then items = value.items
    if items = invalid or items.Count() = 0 then return
    row = parent.CreateChild("ContentNode")
    row.title = title
    for each it in items
        node = row.CreateChild("ContentNode")
        node.title = itemTitle(it)
        node.HDPosterUrl = itemPoster(it)
        node.stream_url = itemStream(it)
        node.path = itemPath(it)
        node.search = false
    end for
end sub

function itemTitle(it as dynamic) as string
    if it.title <> invalid then return it.title
    if it.name <> invalid then return it.name
    return "Untitled"
end function

function itemPoster(it as dynamic) as string
    if it.poster_url <> invalid then return it.poster_url
    if it.poster <> invalid then return it.poster
    if it.art <> invalid then return it.art
    return ""
end function

function itemStream(it as dynamic) as string
    if it.stream_url <> invalid then return it.stream_url
    if it.url <> invalid then return it.url
    return ""
end function

function itemPath(it as dynamic) as string
    if it.path <> invalid then return it.path
    return ""
end function

sub onItemSelected()
    row = m.rows.rowItemSelected[0]
    col = m.rows.rowItemSelected[1]
    rowNode = m.rows.content.GetChild(row)
    if rowNode = invalid then return
    item = rowNode.GetChild(col)
    if item = invalid then return
    if item.search = true then
        searchKeyboard()
        return
    end if
    playItem(item)
end sub

sub searchKeyboard()
    kb = CreateObject("roSGNode", "Keyboard")
    kb.text = ""
    kb.observeField("text", "onSearchText")
    kb.observeField("close", "onSearchClose")
    m.top.appendChild(kb)
    kb.setFocus(true)
    m.keyboard = kb
    m.mode = "search"
end sub

sub onSearchText()
    m.pendingSearch = m.keyboard.text
end sub

sub onSearchClose()
    if m.keyboard <> invalid then m.keyboard.visible = false
    m.keyboard = invalid
    if m.pendingSearch <> invalid and m.pendingSearch <> "" then
        result = apiGet("/api/v1/catalog/search?q=" + urlEncode(m.pendingSearch))
        rows = CreateObject("roSGNode", "ContentNode")
        addRows(rows, "Results", result)
        m.rows.content = rows
        m.rows.setFocus(true)
    end if
end sub

sub playItem(item as object)
    url = item.stream_url
    if url = "" and item.path <> "" then
        url = m.host + "/api/stream?path=" + urlEncode(item.path)
    end if
    if url = "" then
        m.status.text = "This item has no direct stream. Use the host web UI."
        return
    end if
    content = CreateObject("roSGNode", "ContentNode")
    content.url = url
    content.title = item.title
    content.streamFormat = ""
    m.video.content = content
    m.video.visible = true
    m.video.control = "play"
    m.video.setFocus(true)
end sub

function onKeyEvent(key as string, press as boolean) as boolean
    if press and key = "back" and m.video.visible = true then
        m.video.control = "stop"
        m.video.visible = false
        m.rows.setFocus(true)
        return true
    end if
    return false
end function

function apiGet(path as string) as dynamic
    url = m.host + path
    xfer = CreateObject("roUrlTransfer")
    xfer.setUrl(url)
    xfer.setCertificatesFile("common:/certs/ca-bundle.crt")
    if m.token <> "" then xfer.AddHeader("Authorization", "Bearer " + m.token)
    xfer.AddHeader("Accept", "application/json")
    raw = xfer.GetToString()
    if raw = "" then return invalid
    return ParseJson(raw)
end function

function urlEncode(s as string) as string
    xfer = CreateObject("roUrlTransfer")
    return xfer.Escape(s)
end function
