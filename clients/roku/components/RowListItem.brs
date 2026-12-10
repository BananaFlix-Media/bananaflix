sub init()
    m.poster = m.top.findNode("poster")
    m.label = m.top.findNode("label")
    m.top.observeField("itemContent", "onContent")
end sub

sub onContent()
    item = m.top.itemContent
    if item = invalid then return
    m.label.text = item.title
    if item.HDPosterUrl <> invalid and item.HDPosterUrl <> "" then
        m.poster.uri = item.HDPosterUrl
    end if
end sub
