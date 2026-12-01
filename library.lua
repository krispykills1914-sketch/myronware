
--!nocheck
--[[
	myronware UI library (library.lua)
	Load it with: local Library = loadstring(game:HttpGet("<raw url of this file>"))()
	See example.lua for the full mock UI. Re-running replaces the previous instance.
	Images are embedded below and written to workspace/myronware/assets on first run.
]]

local genv = getgenv()
if genv.Myronware and genv.Myronware.Destroy then
	pcall(genv.Myronware.Destroy)
end

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local ROOT = "myronware"
for _, dir in { ROOT, `{ROOT}/fonts`, `{ROOT}/assets` } do
	pcall(function() if not isfolder(dir) then makefolder(dir) end end)
end

-- ---------------------------------------------------------------------
-- Geist font (Regular / Medium / SemiBold / Bold)
-- ---------------------------------------------------------------------
local FONT_URL = "https://raw.githubusercontent.com/vercel/geist-font/main/packages/next/dist/fonts/geist-sans/Geist-%s.ttf"
local WEIGHTS = { Regular = 400, Medium = 500, SemiBold = 600, Bold = 700 }

local function loadGeist(): string?
	local ok, result = pcall(function()
		local faces = {}
		for name, weight in WEIGHTS do
			local path = `{ROOT}/fonts/Geist-{name}.ttf`
			if not isfile(path) then
				local got, body = pcall(game.HttpGet, game, string.format(FONT_URL, name))
				if got and body:sub(1, 4) == "\0\1\0\0" then writefile(path, body) end
			end
			if isfile(path) then
				table.insert(faces, { name = name, weight = weight, style = "normal", assetId = getcustomasset(path) })
			end
		end
		if #faces == 0 then return nil end
		writefile(`{ROOT}/fonts/Geist.json`, HttpService:JSONEncode({ name = "Geist", faces = faces }))
		return getcustomasset(`{ROOT}/fonts/Geist.json`)
	end)
	if ok and result then return result end
	warn("[myronware] Geist failed to load, using Gotham:", result)
	return nil
end

local familyId = loadGeist()
local Weight = Enum.FontWeight
local function font(weight: Enum.FontWeight?): Font
	if familyId then return Font.new(familyId, weight or Weight.Regular) end
	return Font.fromEnum(Enum.Font.Gotham)
end

-- ---------------------------------------------------------------------
-- Embedded images (base64 PNGs) -> workspace/myronware/assets
--   atlas12 / atlas16 / atlas64 : 72 icons rendered from Lucide SVGs (lucide.dev, ISC license)
--     at exact pixel sizes, so 12px and 16px icons map 1:1 to screen pixels (64px for anything bigger)
--   checker : alpha checkerboard tile
-- Use any icon with Library:Icon(name, size, props); names are in Library.IconNames.
-- ---------------------------------------------------------------------
local ASSET_DATA = {
	atlas12 = table.concat({
		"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",
		"/mhI9X/S9HMNpeMS2QAAAABJRU5ErkJggg==",
	}),
	atlas16 = table.concat({
		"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",
		"4Y7/B0B+GlxWOdx0AAAAAElFTkSuQmCC",
	}),
	atlas64 = table.concat({
		"iVBORw0KGgoAAAANSUhEUgAAAkAAAAIACAQAAADAyxvRAADRqUlEQVR42uxdZ5gURRN+78iSc5ScMwYyEgQEyeBhzhJUJJgw",
		"kdVPRRQQUIIBlAwCopKDggomBA6QnHOQnKG+H7c3Wz3TM9MTdm8Xtvp5YG5nunu6p6emqrrqrThCjGIUoxilDMXHpiBGMYpR",
		"SlHq2BRELeVBGeQFcBibceSmG/2tyIucqA7gdxzHYey9CcefDZkAnMXJ6B1/jAFFJzXFW6ijya/XsRJvY9FNwXQboAFqoDQy",
		"6c6cxRasxjIsx9HY+KOH4mI2oKijtPgUT0l+H4tuuHzDjjoDWuIxNLP9ZF7Hb5iAyTgTG3+MAcUoBE8ME/GgyblJeAReH2gF",
		"NEZVZDQ9fxB/4TuclJzJjla4HflNa57DP1iEjS7uKRd6oBuyOajxH0ZgGI77OO+lcDcKohCAvTiAxdhmemV21MRuV+OM5PGH",
		"iihWoqs8Q1b0lKe209DbdIXsaR81N9S9l/Yr1LxCAymNo3tKR33oLLmhM/QmpfNhxtPTS7TB0PoGepHSS66uTyeJiCiRXqYM",
		"PvSekebT1RQdf0hL7IWOrpKa9tmwhtQeWn9HeXFfoTuFmtXosnLdgQ7uqBFtIS+0mRp4nPEE2m3a+i7qYLh+HTu/lxI89t6I",
		"TqTw+GMMKFZYacgW129UheIojqrSKvZrfddtl1eSfpJpjVB3rYOaV6ic0v2kokF0TVL/AE2k7tSUftR++ZGaUg+aRAclV1+j",
		"AZTK5YzEUX/b0QyjeKHOed35oa4/CXbjL0nZKQ2loexU0qfxx1EHmkZ76BKFgi7RHppK7SguxoCit7yuPc6zlEv7NTed037v",
		"7brtng4XVH6tZkGHNV9QuJtstNRQ7xgNo9u1K6Zpv0/TfruThtMxQ73FlNUV+/laaTTjhVrfSc7Huejdfvyy4mX8JelPCgf9",
		"TiWCvca24aOL8mlH/+CYdnwU/6B24LiA67araEf78JvpVQnaUTUcNNQEppvWrIVCgaPbbO8lP+ajsvDLPnyIsThvU+8P/IHX",
		"0QmvCPNwN35CMxxyOB9v4BGduXQTdiEORVAOcez3x7AJ72l/dcLnaC44+D6GPejjsG/j+IHxeC6E46+EZcgZljV8J1ajARJj",
		"RuhoLN9o35HvTL67X7tuWyZRGEuQOmq/dWS/em0fBMpP23TC+//oFkftZaT3dVaprZTP0WzUEtSfM9SPCjKJbwCdEdScGkLd",
		"gtSXTrPzV6m6o77149fPt4rp2tn4M9FOCiftoExJPcdCMSKV0qM4iiKV8FtuNNOOdwhndmpHzZBLOJMKRVEc6aJo5NkwHyXY",
		"35tRHa/bfvv1W/69UQNb2S8lMQ9ZHbTwLns3ElEZA7Bf+3s/+qGK9g0H4jFYqLsfA1EZ/7Bn8KmH8bshp+N/CUXD+oyL4UXc",
		"VJ7Q2dADJbAAEx3VqorOAMawpYQw1E+Dp/Ak7kAqAGexDEOxFABQA58zIXmVUGcVums+I8vxNFYHRO+eaIBMAK7hT3yJz3E1",
		"4p9UKswUlI+ZeAJnXbW0Brfja7RhT2MGmuGaUt0maKAdb0N9nDBcsQMNsFpjFPVwN5YI53ehMVagnKZ0Ngo8Rafjv64xwjQh",
		"G38cOjFFcwIWhcShNS2a4lFNee2MQaCbRQXLT5sCol8fB7Wq0gUiIrpILV312pIuEhHRBarqoFYpYSM32Wz3Mc2n6+yXw5RW",
		"5y1zmJ29TvPoY/rD0M4/VDLiVbBBwh1/YbGHpNJeKvpMaK+f4lMYw9Qrc7NvdfZMRkvO3848eCYr9qwff9AJ4C1XO2kq46/A",
		"rugT0jexH+up/M2yCxZkP0RHHNQbxWwQLV2wn+Bm5ijlWqXpkJIO3clQs7NSvYMWLCgSGFAjwfLyqQ82qzjGTIiuKrkpxLMN",
		"7RmWV37LNsfjJeens5UXp+T3ox//cvb5iHO1l2c//ubsihwhfRdzsp6a3Rw2oPxYirKehceZaOmoRkvMRFrH/aTBJORVuO5L",
		"jDX8NgbjlXbRJjsW5cNH6fAZW5Ez0c3y6mOSI5mr/7OYwxSczxSey61st3Gy5ZVT2DqT7T9+w+x3pV2Nfx7bpezqKtTBfvyZ",
		"2fGJkD5hHhyS5WbAA9Kzn08c1B2DSy5ZkMh+LmGMYr1uuN32mmvoi2ekZ55CP1y3rX+HzWudktQbpbTjrXjKxl4zBhcBABdt",
		"5vcaHsFm7a+yeElh1QTpd8sruSWuoOT8apNW1cc/g83CMDwnOACokfPxIxYL5k/Jq4vhGScVk81Ls4AVKFkRa6NUq7muVmvl",
		"mKNDzIozjGpQY5qhiwNaQTUt26hJK4Trr9IMakw1aLighqWLSBUsF4v5ukRVlKx0o2iUkoXtNrYpfdpWzWjNxpPOJlItSK2l",
		"ylzQSmQXlmE2/nHCE11Hfehhqk8FFJSvCnQvJVACJdCrbB2dMYzf7PmlpoZ0tyF2Lye1oooSP/pWlNsQOGSsr1s/MfbjNwty",
		"y35A97N6n2i/FqY+NJV+pVn0vqIxuyq9T7PpV5pCb1Fh7dcRrPWEiGRAb7NW3vV9NQxmrfe3ubYBuza3zRqzDoLJws7fY9Or",
		"2fjz0QGJNe86raa2Fn49/SyiBmcoMaBstIaIiNZTTsFKdToQYsJb+CDgnX+Pbf2bhgH5wX6csyD37Af0iVbvOGXzfT6ysbDG",
		"YRHIgDLRfyyk9hbfx5+JReufoIyW15Zh46lreeVd7MpSUok0SLfZ3J/5+GsYIsySabp0pirSDsutiOu69SV/fv2k7DBR+7Wq",
		"ZBdtq2193fqJt/FjGYVRqOpav/Na3z3lxVKUZ39/js4K9hEZzUe7gK0hyRY0jXlW6Kk5vkV67a/LSMB3DnoKGjEXSfF2RMqK",
		"+zEIX+JLDML9SQY9SzqJxZKAjsihDgzvZrBDt0MVOoshCCL2tLW8dg974m0srwyevSAFRW3FLIGbXI9/NRpqYS8i3YeZOmdV",
		"oCSWoxisMaUeVJix4pIjsJaLS34rymxU8voObEAp4wcTSdKPMynIi/QjbtnOt7myGH2ji1i+RF9TUZtai2x8UlJWAlrCQi5v",
		"CcmqyEjHtT4W2Fz7A7MY5bGw2pwyCY1JljqDgaHLbXq0G38+GmOCVvCqzvLzu4I7xgIFCehhKcrUbC0YOi+bh+TAk3m29R2o",
		"YCnhBxOJ7EeNBXllP9wF7So1tLjuWRO4hIvUxaLW3czDZEDEMaA87O6Gh2xljGAznNPyyk5sRFNN/G/i2CeD6GnJFePZ+ecs",
		"+1Mbf3F6lZbSbt3z/48ys2vaKfmDieM3e3596Cgdo4HC+HPTbLpAG6iJDiYmkS7QXF28may+KwbknAW1FCZpVJSzH3sW5J39",
		"gGoJLbxmsuwHWy6s900c6/oIz6OG9KqhDgMK62g16zqs+bGhb/4K3B6ytVGD9dLe8spbBHzHoRJEnVTCzqLRahUfMMwmW/Ws",
		"rU5Ox1+OFptsKkxjlp5+lF1p/GofEH+KAwZUNaBCOWdBIvu5GEYVLFTsx5oF+cF+QNDhscyVLNqnbV/uroY6mWmBcMVqk94f",
		"dcRErrK7u8URlBnRI4a+P2UexXEhWx1xzNHhE5trOwl3vIQqC2er0DJLKNyyujm3Q0ByPv5MdFSrM5j9vtsEp8hq/BHKgMLt",
		"BxPZ7Md8Pvwb7x064XqCwfYjnt9PP9APuk3aC1REV2uyTlG73XSfbJ8DJvK5UPdLBzX3SuCx/tLOTgrpCpmi9fOHbRTVQh2y",
		"4C80gJ6ip2gA/apDKpwvSEgP0FLd+RW26zA4/pUBz50Eaks1La1hsyVzFsdWyEPK449YBhReP5hIZz/y+fB3vAk6WaIdydGA",
		"iPZRm8C3Mo7aCgrDBFPhnuiyBMWYPztVZOftOiaSTRlP5rLEHyaOoet0D+ka6cmMy3aSRnZFPOrNwqb2m4bz22yRiOIEXYPT",
		"OZpEZUxqjWTOiUF3QGu/JPn4I5gBhdMPJvLZj3E+rggyiR/jrUHbWYt87yQr62sfFRJqFWZy0EXKws78IoBS1bD1GF6jgOn8",
		"lcRPKRt9qZC9YY3UG6YQu6JpSFcJD7u09yUuooB1vYY5e4JARwzsqTjZo3FbYyl3ktZ6gV3zSkDZXsIsQPmUx5+CDEglL1gz",
		"zBK8Wzqy4DY//WCS6WHcg+0YpuALYx7zNQZdEaqUZ+J8wPN49ZQJs3E389k5HDi6n4U+tjH01A7fascdNWDUgtin/ToP9yn5",
		"1+RHNYu8YAewxrSVjKhmmRfsbxNY0OosZupHnNOFnHrDY8qlm9vmrNc/FJ7FONxvcX4SOuvu96jQ4yw8iVO2vfAnK6fOkvDj",
		"ItjB/Pg2Yhtqs75Xo6aknZIMpCw4/o6YynyEYIqntQQThLeqKjojHmPxl+H93YlhJmGtxEY9TTUWLDx+MMlbd0m0iYGeOwHc",
		"SMJmiQspFxfnw39pr6zUE/dtZvuJk+x0HZAkvqln46kbGaWppQTg1o+squQpcWqs2M5d9Ku0/q9SL+mg/+/fytJcU4WMEmUs",
		"AXqN1NrEcylIDZUloNSaXPy2ZH4vCSmakt/f9TrEKo+hGOHwg9GLsKosKNzsJ2k+LunUkta+7tYEjZj3a79+wdLQyGrNkxiI",
		"72dG1LiIZUB9bF4/d24co2xadQLwVY5eo0W0kc7QGdpIC+k109RCcfQYfUNvKwXTJpe2CpamSdKVb5YMcgrZB8+2UWZAwWRQ",
		"p9gqGiXdkDhiE/umY0CpHQQkBBWPtJimU8T8Ub5EKoulaGTigp4yyhcsBNU4hB64wLqveMmVMfKHNgmZL6yf0gRM8ISJdFlD",
		"h7oHnyOPpnRnwAXo02S3wPcSGJB5eCpqZjai/GCMX0M7KSglpB/9eJ05KaiUMjYq2AGpCnZQooLdFVPBPKtgoS93myIStmRn",
		"qpu8Ad8Im/4n6GWLRIQRp4KldhiWKZOC/JV+3kY+PMekoOVoiAOmIaeLBennczwbhq+/OF6YSoVu6RYMZ39t147WMamvDWYb",
		"jND5JFduF8DY2isZoQugqoUR+iD+MQWJz4Sqlkbof0yeJN9u8M8I/Q9qWRqhT0aMFHBGMPdy4+1CabCy+DwewZtojdLIjkP4",
		"DfN186c3Jst7taaraKgZofXzqzdCD8KOgBH6MkIASBZqP5gkLXqkbiOzQIpuvFtJP/pteO9SUC3aKriwcWyZS8wMXVi3YXyQ",
		"bcPz2KCVQjameraukGsVfKBl2/DZabw0kbAeFj9ytuHzR4wEZDV+d3nBnI0/ov2ArMMsLun+akn+GGHtWVAksJ9L1NqltzhM",
		"QclER0QROuxrIUN4+8CI46mDkBV8vIUj4lWpf2xyuVc5pGKnjgVlp13KjojNI8IR8VQEqaBW4/eXAcnHn4IMyHlesO/RRlDE",
		"RD+Y730yTHUDmCJWGst0iph/eD/ula9kZdPaPO+EqmOC8EQm6RId90GClmIwP2biEP4BUE0Asr+oSwM8DW0Z+ksqfIXtAlIx",
		"GErOWOX1UBRD8QT7eyiKQBV4fywq6tQfwmYNDbumoID6TbUQTHdoTaVwNwqikIUymqxY7sUBLMY20yuyoyZ2Y6Plejcf/2Xt",
		"HVNPclAcrVBKM19zqqk8/gg0QptJQf5KPypSUKRIP95i5owj/ksY1Y/J6WtZedJWwugsCVucJ1zxl4mh/nHXwaiZFJQv62DU",
		"4JbuoRQPRk1PL+nWlwptoBcpvaS1+nSSiIgS6SXKoOAyoB+/VXCpXJ2bLGSQM6NPoiMWTJUF+c1+rFhQpLEfv1hQbaGFt0xG",
		"9b7lsnrXBI7jTeH+akuvGu4ajqOew5pDJTFwQbozZM+wpgIcR0f2yjulXZJIO55mcrdpr+bjF+E1ctqG0hxUvNcHo5sBia9c",
		"qGK+ZCwoEtmPPyxoEDNtW6XP62yyvXxBCooFDbPnimSbPlIAyXKHBZBsJJPfckjXW3/ySsN06/G8Do35Q+kmufn42+vaP0uJ",
		"NFSSlSJJ+jmgfJ+FFBlQbpptGiprTRdptgTS30dQ+mTI1YshkH6CS2K0zi8o5f1+zNitVxYUxNebZxskOUG3KC7SeN2+mLEs",
		"sPGTTVlI1kUMkjRjSJ5iJgbJOk+61r4mP2i8sCa/M5z/QrpmzcYvh1i9SiMkfjZTlO9xj1JaHhH0ww3N9t8Izc3RNdEZ8BAs",
		"qGKi6oqrgl8QUtjvx9zPab5Hc3TQv9kufHE3HkM3NENFFAKwF4mYr+DVcSaMXtvO6Ws0DhzlRCcMDUEPXZGD9Wak1/GIbu1t",
		"wi5Lr5okz6IiKCfM6GOC13QnfI7mQvKHJ7EH/ZXHT3gQq5FTd3UqPI9yaC742hRHR/bXevyrq1MGlbXjN5RnrYmnOW8SGiN0",
		"uDcpR0u5ayRJP35IQZ8wb1b/0/JkDxhD5ZCoKS8BZWRpg/aHQAbKzKwjxyVAX7UEQ/oZ6kcFldsuSAPYRjrRNR3sSSHqJ5y/",
		"IgGFsxq/WZqdEcJV3dmZHo7Gb/X8Ej1JQImhVMHCyYJGGoYWKbYf/1iQPDFhEepH0+hXmk0fUDWldqrRYJpDv9JU6svQEUfY",
		"GmBTOjHhQNbKe74/ySGs9X6S8xxidT0Vc9x+cVrPWvhJcn6dDSyu1fgzUT/aK1HEKkgtXGsdjt/q+TXSMl44p9PUyA88oEig",
		"OHyGzmEPOXUXZKKOnyRSeuxiHj0jMBmZ0BlthbxPK/GKkI/c6OcxGHXB84LPxmicw8NMjT2AYlI3+WlICBxNF4R5azwXQAVP",
		"RqX9nNiFTIHjK6iuoNhXVTYB3IHfNHPDaRTFfwZVIRj0sA01TLBsrCknfmcZsBpjie58LvyC0tpf9fGzw/HHoSyKoTCe0XyG",
		"gI/xonY8VZvVmbjP0fitn19O1NG8z5zQJfyC4/7gAUWaFBQe6Sf8oPy9FL4q16ivyejjqZ+SP04PlxJKqCUg0FsCemMWxWBT",
		"+2DVzLSZtdxbcsVYtk/lPitHdeaB8xnJ0C6Dz+dr1+NPx/zF1ivNr934o3IbPiVYUF86Skepb5iQbcKfliiNLi+GGX0lrT1e",
		"qe4flCZiGVA64UWZZRHVLT4f6/lNLexEbZTsHnEkgRme1sy3LFRG9pmYxc67H39XpuTYz6/9+FOQAcVHESYLYSByIzcGhh3v",
		"5jI6OAwy+R4dFKOBOV3BgyagpSI9LqijSdQFjynUPIgHcCVin/AldGEBNW3xqeV+XS7JkUx5/5QlSL6GLpLncitDEpjsaQRT",
		"GGKBLHp9IjtfzPX4gwpiZgXjhf34+Q5qjpA+Yb6bdxpAVDGgcNOYQIbwS47ZTzILuhSIzhqjXGsr6mGt4dff8THmC2x3kE4r",
		"T4dBAqueh48liMdrUFcA6Ig8Wo632V+d8IUnRxEgFT7DM+zvAVgBGagdn2svxKPsCtqcLxAx49/Djl8I6fPtLjiTAB6Hd2NT",
		"Et6Jez8nd35S23AHnsBTuBOpAZzGUgzHMgBADXyOCoGr8qC98K2+D7m140Q8E1jojdAdDZEFwBX8gS/wFa5F/KwPRG3NIwZ4",
		"AtnweNK30gVlxdfs6w8swDvS6/Kx48Oe7v6gCVtLJi7f5omY8W/EPhQKHPdDCSxwIb3bU1o0x0PaX3sDfkoUK5FZ0lIxKqqz",
		"AuSiYybxVMO034/q4oVSUVEqZoJOF2k2IATSD4mpgbZIMYTs27udtumCcLMoJEb22cbh+LzK+OX3q58P9fGD+lK4qU9SzzEV",
		"LFLpMnZil05iOYb5CPq9cirG/LHFrc9r2IWdIfmihYpOobkAblEKqzBY26BWo8wYglUoISi397qWJG788X+EHWEd43Z8lHQQ",
		"U8Gii46bGAtzSq5wSucYas40hevPSo5gUbOWpCc5HUI9zENVBDGEXsbD+BCjbWsCQCZ0wcuCWgX8jXs9KlfhJG/jB0pji8Px",
		"n0UbLDcEfIRuFbfRRhJTdqKqvMaS9ubRfs3DYq5fdd12d4dCdBDSM5/Dmi8o3E1WFp4ZDCEYQTU0JwyjChZHNWkkCzklLXd7",
		"Zsu+IksFsx+/nQrmdPxJpQStDovytYrnio290tFVGggPshrFUzzdJiyc+q7bLqcMyJpkUeB11zioeZnKKt1PKuonTfZ8mKZQ",
		"T2rGYNbmUTPqRVMNaZGTwhX62LqtRiIDsho/T7edlnJQGWpGvWiPCXBcH2W33ThqR1NotwRu0A+6RDtpCrURvfhir3R0ldSS",
		"iCARZiG1h9YHKi8mfThlVbqsXLefgzu6Swe/4pQ22sLwg3jivSOen9ARSdobJ+dTYvwpWGKvdLQVa1DWJzy1nYYGKjGSfdRM",
		"Era7T4lxDXDIItPSGy7DIU9Tb1Ovb7O8V33Iryyva0zGaXc+JcafgiVaglFjBM2z9RvmTQGdn+0jntsvhyaoZgHFfgB/4Adp",
		"Tq1saIU7LPKCncUaLMYmF/eUA93RHdkd1DiB4RhuCDmFRb6sHiiBBcxT2T09jHuwHcNM847ZnU+J8afcco4xoKij1BiK5yW/",
		"j0W3qNpud0bp0QqPoZntvu11/IYJmGSaPPFGHz9wCAPwTbSMP8aAopOa4C3U1by4rmEl3sbim2DcOVEfjVADpZFFd+Y0tmAV",
		"lmG5KyiNaBt/RUNu3qTx/4oV2BdVAn2MAUUt5UEZ5AVwCP/i2E03+gLIj5yoAWA1juOgafruG5XKohJO4RYAZ3AyescfY0Ax",
		"ilGMUoxioRgxilGMYgwoRjGKUYwBxShGMYoRwrelG2l0C6ogL9K4qHkFh7AWF0J4b5lQ1cLPJYmOYl1Y9mFuRV5kQyYAZ3ES",
		"h7E3zM8pC4ojV6D/Y9gRJZHm0f621sNZrAsA3aW88FIUxQDswk6G4wjHOKcRVMrSZDrnyfX8HE2k0iG5t+w0XgnyPQlXOF+I",
		"ZigPdaRR9JeQZSo5k9VfNIoSJMlw/S3F6AX6lvYb+t9PM6kbFY35qoes1Apkrd9DpVL8XrLSqyxX2XZ6lbJGfyhGZwfxRNZB",
		"b8+EgP3scnQPR3xnQRkogeYqhIteo5XUWSn62XmgxuO0guV9kNF1+pkei/wAgKiMAtzCIv7Sp+CdxNNjdMjw5I9RD5skAj4z",
		"oDhqTAPoa5pA/ekuH4bVxdfIW79Z0HjHdzDDx95z0SD6z1HvJ2igDhnR66Lr7IAF76RnwpI46WYq7YUZbp9i99GQ/rEIfW0e",
		"LgbUjP4Vul7nAQYCBCrjk/QTlIL8VMQyKStfnLL70nc66kNnXc3BGXqT0vlyD7fRH457X62YxzVW1MoYYXbHpMg9lGRphcxo",
		"FpUMPQN6U/JCXqHuHoY22Xf0kYk+TnxdV3fgh1zYiAnebmgzNfBBNXaHD3OZeocpg9vNUHYLc7s77P1nov5C0nGr5z5M3SLk",
		"5lY6mur/bVwO7hZmej5ELVzaENJQKzrMzNEZPE14JRpGiRLZQx2QKonOUiINpYou7iAVDZJKXgdoInWnplSSslMaSkPZqSQ1",
		"pR40iaXX4zahAW50c21Ov5G0uZ4+pgSqHOg/B1WhBBpKiZIrJ8TsQb6U8oaZLR/G3lNRZ/ZmJdMp6k25KTf1plMS0LTOaqvO",
		"+c3caoFOcszlHkxN1kYLT1PVirVU3YPa86mp0uWUASXj0o1QykwRLNloqWR+h9kkDr6ThrPMGcm02OUeRQaGOpjM1j+hSqbX",
		"V6YRDBw2iX70+CGIFRDoJcMzfTFFrT7XaALl1a7IScMk2I1KFiHnsWDf4GHt+CKWIBUaIa32y2d41oUvQFvMQjDFnhdIiXQ4",
		"rzlXtsF3LtuYh4Ywx+Ox82swo6Vorjy2/JiPysIv+/AhxuK8Qt2M6IRXdGnv1qKZUs5V0etkJlqDA118jrdwxKZWXryLJ4VZ",
		"moMOvucjy4VCyICMyALgNM7iIvZ6gOM3p0IohDy6JJBwkOn1CPb5Ep2+EE0Mv9wTBl+fkngXCYZfl+FFQ667cvgIzQxXLkYP",
		"bPTTD6gm24Y9HDD0VmY7NFctvo/hweQNKgIVXLbwqaWG604CSqIRineQX5fR6RL9j25xNIaM9L7OrL/VsWOAOA97Hdi0GujQ",
		"ET/x5UucnurQyzSd/qaT0tk9SX/TNHqJavtier+NRjBPFy+0nT7xaJDPYJAriS44XBHurD4XDf3upscs9I9tTi1CTrfeV7Km",
		"H9Z+f479uiSFGVCjgIr4gWvbz7WQMaCrSkwxG60Vav1LVVyNpJrOgL3GkSL2kFD3N8rlqO/ctEqof7+nZ1qYetJPDkzhF2kZ",
		"dadC5B6e/zsbfyendJ3mKELxy0oLaZv3ht3X5yz1t/FASkM9JJ8HCx8hZ7f1qLAk45iRah070zpFGRAoJ7XyYKIbxu7lD+pC",
		"CZRA/2O/TbMpQfofJVACdaE/2W8fKxj8luj8iTKZXluVRtEoqmp6PjPNFtpapGyOFi19Symj43nMSMsEg2VBl1/hZ2m1S2Zw",
		"nX6jLi7u/HGXbg92dJYedbkmhzOc5+BzGZaCVh/r98+BRciZILibPdw6OrkjSNsci8D+MiBvZQNjP8njKOpqwRXWTNp/sf0j",
		"u/4HCW18YQFdXjWwLXrBggWlos9cZaSYISTgcedXnUVI1jPFcf3iNMSh+6XcJfNDKkbOQeVDQ2+6msmgJPst+6RsDsn6zyk8",
		"++AnyJkUXkWyhUI0w+gc66TRAayprw1nv/NgoY8kBhT8wnRhqqdzb5x/mYT4LPuC2SmQXAH81PLaUdp1oyzV5jGCElhfKRkM",
		"f4GLkPu4Mc5A6jjy/X7Px+xUl2k0S6NoVZ4LeVq+ri5mkdiafJb9Vdz31V9V4u++jdq5aqudxCK0iyq7ZUCFmGB6Xvu6g+VV",
		"vMgE7rxRy4DkiePqO1QDrgkmW9XxpRMY3QwbhcmYGdRMCuKK2CYFd4AF7PoHTaSbR2kGbaKzdJY20XR61ERKelTYkFdV3gaY",
		"KkGX6Ff6hHpQSypPt1J2Sk2pKTvdShWoFfWgEfSbKds6Q/1tzbaVdYb7pfQYFfVg0k5PRekxQRUluuTYJ4wzxWKCNP6sz2s/",
		"lyG54Sl6xcP409ErBh+hXaIUpN7YRFtBfgi7YtQNxoBAD9JRZfZzlB5wNb6+7LotlMXmTlUZECiTEDjzuu1ryD2IIAmL7CmZ",
		"iyP0goRhxtFydk1FJelrm0mc0SCqoxCEmZ7q0jsm6fy2WqbpixcM50ecxzVZGJF5ztZfHcbJzWEfDxDYs5zt89qfqNsyGcPS",
		"f8M1fsMYnUXoGzd+QDXxq+bbsR9ltNTyEHIrbUUuJOdpuA3rlL0NOmKqsp9NqPGCghNyP6YJZ3KjLSojr039w1iHWTqQeLXx",
		"5cIuLR/XZVTHWpuepmkeGtPR0eba27BKm7MzKGqJWPQhXtKO6+IX3dnsmGrwSUmmBXjAkO2qFn7Vjj9AbxsPpv/heQNI3jGM",
		"w9c23iRGqoBH8QxyQp+05xO8YeJN1Rw/ascHUQ/bffWnWYF82l/NsEC5ZlocQ+bA8VD0AjAUPQJ/n0NOH7GBCmAXe6+WoZft",
		"ClSlKviYedZdQREcdOYHZLb9biUsLgmBBFSWpkg8IpzhBU2yCVNVz93t9/jeZle9q9CqugQEAg1mrfe3fNYHtOtWSGQp6yzw",
		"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",
		"XoBnAb75AAAAAElFTkSuQmCC",
	}),
	checker = table.concat({
		"iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAK0lEQVR42mP08vL6z4AHPHnyBJ80AxMDhWDUgMFgAAuheJaR",
		"kRkNxOFvAABeCAer+TDS5wAAAABJRU5ErkJggg==",
	}),
}
local ICON_COLS = 9
local ICON_INDEX = { -- name = cell index (row-major, ICON_COLS per row)
	chevron = 0, check = 1, close = 2, settings = 3, misc = 4, combat = 5,
	players = 6, world = 7, keyboard = 8, danger = 9, copy = 10, paste = 11,
	clock = 12, region = 13, latency = 14, game = 15, fps = 16, brand = 17,
	eye = 18, ["eye-off"] = 19, shield = 20, swords = 21, target = 22, user = 23,
	search = 24, info = 25, lock = 26, unlock = 27, star = 28, heart = 29,
	bell = 30, trash = 31, save = 32, folder = 33, download = 34, upload = 35,
	refresh = 36, undo = 37, plus = 38, minus = 39, sliders = 40, palette = 41,
	sun = 42, moon = 43, flame = 44, skull = 45, zap = 46, home = 47,
	map = 48, compass = 49, camera = 50, message = 51, link = 52, power = 53,
	terminal = 54, bug = 55, cpu = 56, server = 57, sparkles = 58, crown = 59,
	trophy = 60, flag = 61, list = 62, more = 63, ["check-circle"] = 64, ["x-circle"] = 65,
	pipette = 66, layers = 67, package = 68, gauge = 69, mouse = 70, move = 71,
}

local BASE64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function decodeBase64(data: string): string
	local lookup = {}
	for i = 1, 64 do lookup[string.byte(BASE64, i)] = i - 1 end
	local out = buffer.create(#data * 3 // 4 + 3)
	local n = 0
	for i = 1, #data, 4 do
		local a, b, c, d = string.byte(data, i, i + 3)
		local v = bit32.bor(
			bit32.lshift(lookup[a] or 0, 18), bit32.lshift(lookup[b] or 0, 12),
			bit32.lshift(lookup[c] or 0, 6), lookup[d] or 0
		)
		buffer.writeu8(out, n, bit32.rshift(v, 16)); n += 1
		if c and c ~= 61 then buffer.writeu8(out, n, bit32.band(bit32.rshift(v, 8), 255)); n += 1 end
		if d and d ~= 61 then buffer.writeu8(out, n, bit32.band(v, 255)); n += 1 end
	end
	return buffer.readstring(out, 0, n)
end

local Assets, IconErrors = {}, {}
for name, data in ASSET_DATA do
	local path = `{ROOT}/assets/{name}.png`
	local ok, err = pcall(function()
		local bytes = decodeBase64(data)
		if not isfile(path) or readfile(path) ~= bytes then writefile(path, bytes) end
	end)
	-- getcustomasset can fail right after a write on some executors: retry briefly
	for _ = 1, 5 do
		if not ok then break end
		local got, id = pcall(getcustomasset, path)
		if got and id then Assets[name] = id break end
		err = id
		task.wait(0.1)
	end
	if not Assets[name] then IconErrors[name] = tostring(err) end
end

local IconNames = {}
for name in ICON_INDEX do table.insert(IconNames, name) end
table.sort(IconNames)

-- ---------------------------------------------------------------------
-- Theme
-- ---------------------------------------------------------------------
local rgb = Color3.fromRGB
local Theme = {
	Background = rgb(21, 21, 21),
	Window = rgb(25, 25, 25),
	Groupbox = rgb(27, 27, 27),
	Element = rgb(35, 35, 35),
	ElementHover = rgb(44, 44, 44),
	Stroke = rgb(40, 40, 40),
	StrokeHover = rgb(60, 60, 60),
	Text = rgb(228, 228, 228),
	SubText = rgb(138, 138, 138),
	Muted = rgb(84, 84, 84),
	Accent = rgb(162, 184, 255),
	Danger = rgb(235, 102, 102),
}
-- the accent is only used dimmed, and only for "on" states
local function dim(color: Color3): Color3 return color:Lerp(Theme.Background, 0.5) end
Theme.AccentDim = dim(Theme.Accent)

-- ---------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------
local orderCounter = 0
local function order(): number
	orderCounter += 1
	return orderCounter
end

local function make(class: string, props: { [string]: any }?, children: { Instance }?): Instance
	local inst = Instance.new(class)
	for key, value in props or {} do
		if key ~= "Parent" then inst[key] = value end
	end
	for _, child in children or {} do child.Parent = inst end
	if props and props.Parent then inst.Parent = props.Parent end
	return inst
end

local function corner(radius: number) return make("UICorner", { CornerRadius = UDim.new(0, radius) }) end
local function inner(s: UIStroke): UIStroke
	pcall(function() s.BorderStrokePosition = Enum.BorderStrokePosition.Inner end)
	return s
end
local function stroke(color: Color3?)
	return inner(make("UIStroke", { Color = color or Theme.Stroke, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }))
end
local function pad(t: number?, r: number?, b: number?, l: number?)
	return make("UIPadding", {
		PaddingTop = UDim.new(0, t or 0), PaddingRight = UDim.new(0, r or 0),
		PaddingBottom = UDim.new(0, b or 0), PaddingLeft = UDim.new(0, l or 0),
	})
end
local function list(gap: number?, horizontal: boolean?)
	return make("UIListLayout", {
		Padding = UDim.new(0, gap or 0),
		FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
		VerticalAlignment = horizontal and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end
-- lighter-to-darker gradient; it multiplies BackgroundColor3, so color tweens still work
local function shade(bottom: number?, rotation: number?)
	local c = bottom or 0.8
	return make("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(c, c, c)), Rotation = rotation or 90 })
end
local function shadow(transparency: number?)
	local ok, s = pcall(Instance.new, "UIShadow")
	if not ok then return nil end
	pcall(function()
		s.Color = Color3.new(0, 0, 0)
		s.Transparency = transparency or 0.5
		s.BlurRadius = UDim.new(0, 24)
		s.Offset = UDim2.fromOffset(0, 6)
	end)
	return s
end
-- picks the atlas rendered closest to the requested size (12 / 16 are pixel-exact)
local function iconCell(size: number): number
	return size <= 12 and 12 or size <= 16 and 16 or 64
end
local function iconRect(name: string, cell: number): Vector2?
	local index = ICON_INDEX[name]
	if not index then return nil end
	return Vector2.new((index % ICON_COLS) * cell, (index // ICON_COLS) * cell)
end
local function icon(name: string, size: number, props: { [string]: any }?): ImageLabel
	props = props or {}
	local cell = iconCell(size)
	local offset = iconRect(name, cell)
	props.Size = props.Size or UDim2.fromOffset(size, size)
	props.BackgroundTransparency = 1
	props.Image = offset and Assets[`atlas{cell}`] or ""
	props.ImageRectOffset = offset or Vector2.zero
	props.ImageRectSize = offset and Vector2.new(cell, cell) or Vector2.zero
	props.ImageColor3 = props.ImageColor3 or Theme.SubText
	return make("ImageLabel", props)
end

-- chrome: a beveled stroke, light on top fading to dark at the bottom
local function chrome(top: number?, bottom: number?)
	local s = inner(make("UIStroke", { Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }))
	make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(top or 74, top or 74, top or 74)),
			ColorSequenceKeypoint.new(0.35, rgb(44, 44, 44)),
			ColorSequenceKeypoint.new(1, rgb(bottom or 30, bottom or 30, bottom or 30)),
		}),
		Rotation = 90,
		Parent = s,
	})
	return s
end
-- sheen: a 1px highlight along the top edge that fades out at both ends
local function sheen(parent: Instance, inset: number?, transparency: number?)
	local line = make("Frame", {
		Size = UDim2.new(1, -(inset or 10) * 2, 0, 1), Position = UDim2.fromOffset(inset or 10, 1),
		BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = transparency or 0.9,
		BorderSizePixel = 0, ZIndex = 2, Parent = parent,
	})
	make("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = line,
	})
	return line
end
-- motion: short Quart-out tweens (quick start, soft landing), like most product UIs
local Motion = { Hover = 0.15, State = 0.22, Layout = 0.32, Page = 0.38 }
local function tween(inst: Instance, props: { [string]: any }, time: number?): Tween
	local t = TweenService:Create(inst, TweenInfo.new(time or Motion.State, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end
local function isClick(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end
local function isMove(input: InputObject): boolean
	return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- ---------------------------------------------------------------------
-- Library root
-- ---------------------------------------------------------------------
local WINDOW = Vector2.new(600, 430)
local Library = {
	Version = "7.1", Connections = {}, Flags = {}, Theme = Theme, Assets = Assets, IconNames = IconNames,
	IconErrors = IconErrors, Cleanup = {}, ColorClipboard = nil, NotifyToggles = true,
	ToggleKey = Enum.KeyCode.RightShift, Scale = 1,
}
genv.Myronware = Library

local gui = make("ScreenGui", {
	Name = HttpService:GenerateGUID(false),
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ScreenInsets = Enum.ScreenInsets.None,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 100,
	Parent = (gethui and gethui()) or game:GetService("CoreGui"),
})
Library.Gui = gui

local function connect(signal: RBXScriptSignal, fn: (...any) -> ())
	local connection = signal:Connect(fn)
	table.insert(Library.Connections, connection)
	return connection
end

local steppers = {}
connect(RunService.RenderStepped, function(dt)
	for _, step in steppers do step(dt) end
end)

function Library.Destroy()
	for _, connection in Library.Connections do connection:Disconnect() end
	for _, fn in Library.Cleanup do pcall(fn) end
	table.clear(Library.Connections)
	table.clear(steppers)
	gui:Destroy()
	if genv.Myronware == Library then genv.Myronware = nil end
end

-- accent: elements register a refresh function, SetAccent re-runs them
local accentListeners = {}
local function onAccent(fn: () -> ()) table.insert(accentListeners, fn) end
function Library:SetAccent(color: Color3)
	Theme.Accent = color
	Theme.AccentDim = dim(color)
	for _, fn in accentListeners do task.spawn(fn) end
end

-- responsive scale: everything scales down to fit small (mobile) screens
local scales = {}
local function fit()
	local viewport = gui.AbsoluteSize
	if viewport.X < 1 then return end
	Library.Scale = math.clamp(math.min((viewport.X - 24) / WINDOW.X, (viewport.Y - 24) / WINDOW.Y), 0.45, 1)
	for _, s in scales do s.Scale = Library.Scale end
end
local function scaled(parent: Instance): UIScale
	local s = make("UIScale", { Scale = Library.Scale, Parent = parent })
	table.insert(scales, s)
	return s
end
connect(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
fit()

-- coordinates: AbsolutePosition here is offset by the top bar inset, the mouse is not
local function mouse(): Vector2
	return UserInputService:GetMouseLocation() + gui.AbsolutePosition
end
local function toGui(absolute: Vector2): Vector2
	return absolute - gui.AbsolutePosition
end
local function inside(frame: GuiObject): boolean
	if not frame.Visible then return false end
	local m, p, s = mouse(), frame.AbsolutePosition, frame.AbsoluteSize
	return m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
end
local function unscale(px: number): number
	return px / Library.Scale
end

-- popups (dropdown menus, color picker) close each other and on outside clicks
local popups = {}
local function closePopups(except: any?)
	for close in popups do
		if close ~= except then close() end
	end
end

local function text(props: { [string]: any }, children: { Instance }?): TextLabel
	props.BackgroundTransparency = 1
	props.TextColor3 = props.TextColor3 or Theme.Text
	props.TextSize = props.TextSize or 13
	props.FontFace = props.FontFace or font()
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return make("TextLabel", props, children)
end

local function hitbox(parent: Instance, zIndex: number?): TextButton
	return make("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "",
		AutoButtonColor = false, ZIndex = zIndex or 1, Parent = parent,
	})
end

-- ---------------------------------------------------------------------
-- Panels: every floating overlay / window is a transparent root (position, drag, scale),
-- a shadow layer, and a CanvasGroup holding the content that fades in/out as one piece.
-- Panels can size themselves from their content (tweened), and all of them hide while
-- the Roblox escape menu is open.
-- ---------------------------------------------------------------------
local GuiService = game:GetService("GuiService")
local panels = {}
local escMenuOpen = GuiService.MenuIsOpen

local function panel(options: { [string]: any })
	local zIndex, radius = options.ZIndex or 10, options.Radius or 8
	local root = make("Frame", {
		Size = options.Size or UDim2.fromOffset(200, 100), Position = options.Position or UDim2.new(),
		AnchorPoint = options.AnchorPoint or Vector2.zero, BackgroundTransparency = 1, Active = true,
		Visible = false, ZIndex = zIndex, Parent = options.Parent or gui,
	})
	local scale = scaled(root)
	local FOLDED, LINE, OPEN = UDim2.new(0.3, 0, 0, 2), UDim2.new(1, 0, 0, 2), UDim2.fromScale(1, 1)

	-- shadow layer + group fold from / into a line through the center
	local shadowTransparency, shadowFx, shadowLayer = options.Shadow or 0.55, nil, nil
	if options.Shadow ~= false then
		shadowLayer = make("Frame", {
			Size = FOLDED, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			BackgroundTransparency = 1, ZIndex = zIndex, Parent = root,
		}, { corner(radius) })
		shadowFx = shadow(1)
		if shadowFx then shadowFx.Parent = shadowLayer end
	end
	local group = make("CanvasGroup", {
		Size = FOLDED, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = options.Color or Theme.Window, BackgroundTransparency = options.Transparency or 0,
		GroupTransparency = 1, ZIndex = zIndex, Parent = root,
	}, { corner(radius) })
	if options.Chrome ~= false then chrome().Parent = group end
	if options.Shade ~= false then shade(0.78).Parent = group end
	-- content keeps the panel's full size while the group around it folds, so nothing squashes
	local content = make("Frame", {
		Size = root.Size, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1, Parent = group,
	})
	connect(root:GetPropertyChangedSignal("Size"), function() content.Size = root.Size end)

	local P = { Root = root, Group = group, Canvas = content, Scale = scale, Wanted = false, Shown = false, Version = 0 }
	local function shape(size: UDim2, time: number): Tween
		if shadowLayer then tween(shadowLayer, { Size = size }, time) end
		return tween(group, { Size = size }, time)
	end
	function P:Refresh(instant: boolean?)
		local show = P.Wanted and not escMenuOpen
		if show == P.Shown then return end
		P.Shown = show
		P.Version += 1
		local id = P.Version
		if instant then
			root.Visible = show
			group.Size = show and OPEN or FOLDED
			if shadowLayer then shadowLayer.Size = group.Size end
			group.GroupTransparency = show and 0 or 1
			if shadowFx then shadowFx.Transparency = show and shadowTransparency or 1 end
			return
		end
		if show then
			-- unfold: widen the line, then open it vertically
			root.Visible = true
			tween(group, { GroupTransparency = 0 }, 0.2)
			if shadowFx then tween(shadowFx, { Transparency = shadowTransparency }, 0.4) end
			shape(LINE, 0.16).Completed:Once(function()
				if id == P.Version then shape(OPEN, 0.32) end
			end)
		else
			-- fold: close vertically into the line, then shrink it into the center
			if shadowFx then tween(shadowFx, { Transparency = 1 }, 0.18) end
			shape(LINE, 0.18).Completed:Once(function()
				if id ~= P.Version then return end
				tween(group, { GroupTransparency = 1 }, 0.12)
				shape(FOLDED, 0.12).Completed:Once(function()
					if id == P.Version then root.Visible = false end
				end)
			end)
		end
	end
	function P:SetVisible(value: boolean, instant: boolean?)
		P.Wanted = value
		P:Refresh(instant)
	end
	-- size from content: measure() returns the wanted size; changes are tweened
	function P:FitTo(measure: () -> Vector2)
		local last: Vector2? = nil
		table.insert(steppers, function()
			local target = measure()
			if last and (target - last).Magnitude < 0.5 then return end
			local first = last == nil or not root.Visible
			last = target
			local size = UDim2.fromOffset(math.ceil(target.X), math.ceil(target.Y))
			if first then root.Size = size else tween(root, { Size = size }, Motion.Layout) end
		end)
	end
	table.insert(panels, P)
	return P
end

local escListeners = {}
local function refreshEscape(open: boolean)
	escMenuOpen = open
	if open then closePopups() end
	for _, p in panels do p:Refresh() end
	for _, fn in escListeners do task.spawn(fn, open) end
end
connect(GuiService.MenuOpened, function() refreshEscape(true) end)
connect(GuiService.MenuClosed, function() refreshEscape(false) end)

-- smooth dragging: input sets a target, RenderStepped glides toward it
local function draggable(handle: GuiObject, frame: GuiObject)
	local target = frame.Position
	local dragging, start, origin = false, Vector2.zero, target
	connect(handle.InputBegan, function(input)
		if isClick(input) then dragging, start, origin = true, mouse(), target end
	end)
	connect(UserInputService.InputChanged, function(input)
		if dragging and isMove(input) then
			local delta = mouse() - start
			target = UDim2.new(origin.X.Scale, origin.X.Offset + delta.X, origin.Y.Scale, origin.Y.Offset + delta.Y)
		end
	end)
	connect(UserInputService.InputEnded, function(input) if isClick(input) then dragging = false end end)
	table.insert(steppers, function(dt)
		if frame.Position ~= target then
			local p = frame.Position:Lerp(target, 1 - math.exp(-dt * 20))
			local d = Vector2.new(p.X.Offset - target.X.Offset, p.Y.Offset - target.Y.Offset)
			frame.Position = d.Magnitude < 0.3 and target or p
		end
	end)
	return function(position: UDim2, glide: boolean?)
		target = position
		if not glide then frame.Position = position end
	end
end

local function wrapper(parent: Instance): Frame
	return make("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1, LayoutOrder = order(), Parent = parent,
	}, { list(0) })
end

-- collapsible area; the clip region is 4px wider so strokes on the right edge never get cut
local function expander(parent: Instance, hasContent: (() -> boolean)?)
	local holder = make("Frame", { Size = UDim2.new(1, 4, 0, 0), BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = 2, Parent = parent })
	local inner = make("Frame", { Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = holder })
	local open = false
	local function height(): number
		if hasContent and not hasContent() then return 0 end
		return unscale(inner.AbsoluteSize.Y)
	end
	connect(inner:GetPropertyChangedSignal("AbsoluteSize"), function()
		if open then holder.Size = UDim2.new(1, 4, 0, height()) end
	end)
	-- clipping is only on while animating (or closed), so nothing inside an open area ever gets cut
	local version = 0
	return inner, function(value: boolean, instant: boolean?)
		open = value
		version += 1
		local id = version
		local size = UDim2.new(1, 4, 0, value and height() or 0)
		if instant then
			holder.Size = size -- set directly: a 0s tween would land a frame late and undo the measured height
			holder.ClipsDescendants = not value
		else
			holder.ClipsDescendants = true
			tween(holder, { Size = size }, Motion.Layout).Completed:Once(function()
				if id == version and open then holder.ClipsDescendants = false end
			end)
		end
	end
end

-- checkerboard behind anything with alpha
local function checker(parent: Instance, radius: number, tile: number?): ImageLabel
	return make("ImageLabel", {
		Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = Assets.checker or "",
		ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(tile or 8, tile or 8),
		ResampleMode = Enum.ResamplerMode.Pixelated, Parent = parent,
	}, { corner(radius) })
end

-- public icon helper for future UI: Library:Icon("danger", 14, { Parent = frame })
function Library:Icon(name: string, size: number?, props: { [string]: any }?): ImageLabel
	return icon(name, size or 16, props)
end

-- acrylic: real backdrop blur behind a frame. A near-invisible glass part sits just past the
-- camera's near plane exactly behind the frame, and a near-range DepthOfField blurs it.
local acrylicDof
local acrylicCount = 0
local function acrylic(frame: GuiObject, clip: GuiObject?, owner: any?)
	if not acrylicDof then
		acrylicDof = make("DepthOfFieldEffect", {
			Name = HttpService:GenerateGUID(false), FarIntensity = 0, FocusDistance = 51.6,
			InFocusRadius = 50, NearIntensity = 1, Enabled = false, Parent = game:GetService("Lighting"),
		})
		table.insert(Library.Cleanup, function() acrylicDof:Destroy() end)
	end
	local part = make("Part", {
		Name = HttpService:GenerateGUID(false), Material = Enum.Material.Glass, Color = Color3.new(0, 0, 0),
		Transparency = 0.98, Size = Vector3.new(1, 1, 0), Anchored = true, CanCollide = false,
		CanQuery = false, CanTouch = false, CastShadow = false, Locked = true,
	})
	local mesh = make("SpecialMesh", { MeshType = Enum.MeshType.Brick, Offset = Vector3.new(0, 0, -0.000001), Parent = part })
	table.insert(Library.Cleanup, function() part:Destroy() end)

	local shown = false
	local function setShown(value: boolean)
		if shown == value then return end
		shown = value
		acrylicCount += value and 1 or -1
		acrylicDof.Enabled = acrylicCount > 0
		part.Parent = value and workspace.CurrentCamera or nil
	end
	local function visibleChain(): boolean
		local current = frame
		while current and current:IsA("GuiObject") do
			if not current.Visible then return false end
			current = current.Parent
		end
		return true
	end
	table.insert(steppers, function()
		local camera = workspace.CurrentCamera
		-- AbsolutePosition here is already in ScreenPointToRay space (below the top bar inset)
		local p, s = frame.AbsolutePosition, frame.AbsoluteSize
		if clip then -- intersect with the clipping frame
			local cp, cs = clip.AbsolutePosition, clip.AbsoluteSize
			local x0, y0 = math.max(p.X, cp.X), math.max(p.Y, cp.Y)
			local x1, y1 = math.min(p.X + s.X, cp.X + cs.X), math.min(p.Y + s.Y, cp.Y + cs.Y)
			p, s = Vector2.new(x0, y0), Vector2.new(x1 - x0, y1 - y0)
		end
		local visible = visibleChain() and s.X > 8 and s.Y > 8
			and (not owner or (owner.Shown and owner.Group.GroupTransparency < 0.5))
		setShown(visible)
		if not visible or not camera then return end
		local inset = 3
		local function point(x: number, y: number): Vector3
			local ray = camera:ScreenPointToRay(x, y)
			return ray.Origin + ray.Direction * 0.001
		end
		local tl = point(p.X + inset, p.Y + inset)
		local tr = point(p.X + s.X - inset, p.Y + inset)
		local br = point(p.X + s.X - inset, p.Y + s.Y - inset)
		part.CFrame = CFrame.fromMatrix((tl + br) / 2, camera.CFrame.XVector, camera.CFrame.YVector, camera.CFrame.ZVector)
		mesh.Scale = Vector3.new((tr - tl).Magnitude, (tr - br).Magnitude, 0)
	end)
end

-- ---------------------------------------------------------------------
-- Color picker overlay: one shared, draggable popover anchored on the swatch
-- ---------------------------------------------------------------------
local Picker
local function getPicker()
	if Picker then return Picker end
	local W, HEIGHT, PAD = 232, 236, 12
	local inner = W - PAD * 2
	local P = { H = 0, S = 0, V = 1, A = 1, Target = nil, Anchor = nil }

	local pickerPanel = panel({ Size = UDim2.fromOffset(W, HEIGHT), AnchorPoint = Vector2.new(1, 0), ZIndex = 40, Radius = 8 })
	local root = pickerPanel.Canvas
	sheen(root)
	local header = make("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Parent = root })
	local title = text({ Size = UDim2.new(1, -50, 1, 0), Position = UDim2.fromOffset(PAD, 0), FontFace = font(Weight.SemiBold), Parent = header })
	local close = make("TextButton", {
		Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -31, 0.5, -11), BackgroundColor3 = Theme.ElementHover,
		BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = header,
	}, { corner(5) })
	local closeIcon = icon("close", 12, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = close })
	make("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 34), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = root })

	local sv = make("Frame", { Size = UDim2.fromOffset(inner, 140), Position = UDim2.fromOffset(PAD, 44), Parent = root }, { corner(5) })
	make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = sv }, {
		corner(5), make("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
	})
	make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), Parent = sv }, {
		corner(5), make("UIGradient", { Transparency = NumberSequence.new(1, 0), Rotation = 90 }),
	})
	local svCursor = make("Frame", {
		Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 3, Parent = sv,
	}, { corner(5), make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 1.5 }) })

	local hueKeys = {}
	for i = 0, 6 do
		table.insert(hueKeys, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1)))
	end
	local function bar(y: number): Frame
		return make("Frame", { Size = UDim2.fromOffset(inner, 10), Position = UDim2.fromOffset(PAD, y), BackgroundTransparency = 1, Parent = root })
	end
	local function barCursor(parent: Instance): Frame
		return make("Frame", {
			Size = UDim2.fromOffset(4, 14), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 3, Parent = parent,
		}, { corner(2), stroke(rgb(18, 18, 18)) })
	end
	local hueBar = bar(194)
	make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = hueBar }, {
		corner(5), make("UIGradient", { Color = ColorSequence.new(hueKeys) }),
	})
	local alphaBar = bar(214)
	checker(alphaBar, 5, 10)
	local alphaFill = make("Frame", { Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = alphaBar }, {
		corner(5), make("UIGradient", { Transparency = NumberSequence.new(1, 0) }),
	})
	local hueCursor, alphaCursor = barCursor(hueBar), barCursor(alphaBar)

	-- cursors are set directly (no tween) so they sit exactly under the mouse
	function P:Sync(push: boolean?)
		local color = Color3.fromHSV(P.H, P.S, P.V)
		sv.BackgroundColor3 = Color3.fromHSV(P.H, 1, 1)
		svCursor.Position = UDim2.fromScale(P.S, 1 - P.V)
		hueCursor.Position = UDim2.fromScale(P.H, 0.5)
		alphaCursor.Position = UDim2.fromScale(P.A, 0.5)
		alphaFill.BackgroundColor3 = color
		if push and P.Target then P.Target:_apply(color, P.A) end
	end

	local mode: string? = nil
	local function relative(frame: GuiObject): (number, number)
		local m, p, s = mouse(), frame.AbsolutePosition, frame.AbsoluteSize
		return math.clamp((m.X - p.X) / s.X, 0, 1), math.clamp((m.Y - p.Y) / s.Y, 0, 1)
	end
	local function drag()
		if mode == "sv" then
			local x, y = relative(sv)
			P.S, P.V = x, 1 - y
		elseif mode == "hue" then
			local x = relative(hueBar)
			P.H = math.min(x, 0.999)
		elseif mode == "alpha" then
			local x = relative(alphaBar)
			P.A = x
		end
		P:Sync(true)
	end
	for name, frame in { sv = sv, hue = hueBar, alpha = alphaBar } do
		connect(hitbox(frame, 4).InputBegan, function(input)
			if isClick(input) then mode = name; drag() end
		end)
	end
	connect(UserInputService.InputChanged, function(input) if mode and isMove(input) then drag() end end)
	connect(UserInputService.InputEnded, function(input) if isClick(input) then mode = nil end end)

	local place = draggable(header, pickerPanel.Root)

	function P:Close()
		if not P.Target then return end
		P.Target:_active(false)
		P.Target, P.Anchor = nil, nil
		pickerPanel:SetVisible(false)
	end
	P.CloseFn = function() P:Close() end
	popups[P.CloseFn] = true

	-- opens right on top of the swatch that was clicked (top-right corners aligned)
	function P:Open(target, anchor: GuiObject)
		if P.Target == target then return P:Close() end
		closePopups(P.CloseFn)
		local wasOpen = P.Target ~= nil
		if P.Target then P.Target:_active(false) end
		P.Target, P.Anchor = target, anchor
		target:_active(true)
		P.H, P.S, P.V = target.Color:ToHSV()
		P.A = target.Alpha
		title.Text = target.Title
		P:Sync(false)

		local s, viewport = Library.Scale, gui.AbsoluteSize
		local a = toGui(anchor.AbsolutePosition)
		local x = math.clamp(a.X + anchor.AbsoluteSize.X, W * s + 8, viewport.X - 8)
		local y = math.clamp(a.Y, 8, viewport.Y - HEIGHT * s - 8)
		place(UDim2.fromOffset(x, y), wasOpen)
		if not wasOpen then pickerPanel:SetVisible(true) end
	end

	connect(UserInputService.InputBegan, function(input)
		if isClick(input) and P.Target and not inside(root) and not (P.Anchor and inside(P.Anchor)) then P:Close() end
	end)
	connect(close.MouseEnter, function()
		tween(close, { BackgroundTransparency = 0 }, Motion.Hover)
		tween(closeIcon, { ImageColor3 = Theme.Text }, Motion.Hover)
	end)
	connect(close.MouseLeave, function()
		tween(close, { BackgroundTransparency = 1 }, Motion.Hover)
		tween(closeIcon, { ImageColor3 = Theme.SubText }, Motion.Hover)
	end)
	connect(close.MouseButton1Click, function() P:Close() end)

	Picker = P
	return P
end

-- ---------------------------------------------------------------------
-- Color context menu (right-click a swatch): copy / paste
-- ---------------------------------------------------------------------
local ContextMenu
local function getContextMenu()
	if ContextMenu then return ContextMenu end
	local M = { Target = nil }
	local menuPanel = panel({ Size = UDim2.fromOffset(160, 66), ZIndex = 50, Radius = 7 })
	local root = menuPanel.Canvas
	list(2).Parent = root
	pad(4, 4, 4, 4).Parent = root

	local function item(name: string, iconName: string)
		local enabled = true
		local button = make("TextButton", {
			Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = Theme.ElementHover, BackgroundTransparency = 1,
			AutoButtonColor = false, Text = "", LayoutOrder = order(), ZIndex = 51, Parent = root,
		}, { corner(5) })
		local glyph = icon(iconName, 16, { Position = UDim2.new(0, 8, 0.5, -8), ZIndex = 52, Parent = button })
		local label = text({
			Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(31, 0), Text = name,
			TextColor3 = Theme.SubText, FontFace = font(Weight.Medium), ZIndex = 52, Parent = button,
		})
		local function paint(hovered: boolean)
			local color = not enabled and Theme.Muted or hovered and Theme.Text or Theme.SubText
			tween(button, { BackgroundTransparency = (hovered and enabled) and 0 or 1 }, Motion.Hover)
			tween(label, { TextColor3 = color }, Motion.Hover)
			tween(glyph, { ImageColor3 = color }, Motion.Hover)
		end
		connect(button.MouseEnter, function() paint(true) end)
		connect(button.MouseLeave, function() paint(false) end)
		return button, function(on: boolean) enabled = on; paint(false) end, function() return enabled end
	end

	local copy = item("Copy color", "copy")
	local paste, setPasteEnabled, pasteEnabled = item("Paste color", "paste")
	local clip = make("Frame", {
		Size = UDim2.fromOffset(18, 10), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0),
		ZIndex = 52, Visible = false, Parent = paste,
	}, { corner(5), stroke() })

	function M:Close()
		if not M.Target then return end
		M.Target = nil
		menuPanel:SetVisible(false)
	end
	M.CloseFn = function() M:Close() end
	popups[M.CloseFn] = true

	function M:Open(target)
		closePopups(M.CloseFn)
		M.Target = target
		local clipboard = Library.ColorClipboard
		setPasteEnabled(clipboard ~= nil)
		clip.Visible = clipboard ~= nil
		if clipboard then
			clip.BackgroundColor3 = clipboard.Color
			clip.BackgroundTransparency = 1 - clipboard.Alpha
		end
		local s, viewport, at = Library.Scale, gui.AbsoluteSize, toGui(mouse())
		menuPanel.Root.Position = UDim2.fromOffset(
			math.clamp(at.X + 4, 8, viewport.X - 160 * s - 8),
			math.clamp(at.Y + 4, 8, viewport.Y - 72 * s - 8)
		)
		menuPanel:SetVisible(true)
	end

	connect(copy.MouseButton1Click, function()
		local target = M.Target
		if not target then return end
		Library.ColorClipboard = { Color = target.Color, Alpha = target.Alpha }
		pcall(setclipboard, "#" .. target.Color:ToHex():upper())
		M:Close()
	end)
	connect(paste.MouseButton1Click, function()
		local target, clipboard = M.Target, Library.ColorClipboard
		if not (target and clipboard and pasteEnabled()) then return end
		target:Set(clipboard.Color, clipboard.Alpha)
		M:Close()
	end)
	connect(UserInputService.InputBegan, function(input)
		local clicked = isClick(input) or input.UserInputType == Enum.UserInputType.MouseButton2
		if clicked and M.Target and not inside(root) then
			-- defer, so a right-click that re-opens the menu on another swatch wins
			task.defer(function() if M.Target and not inside(root) and input.UserInputType ~= Enum.UserInputType.MouseButton2 then M:Close() end end)
		end
	end)

	ContextMenu = M
	return M
end

-- ---------------------------------------------------------------------
-- Glass overlays (Hotkeys, Extra): a solid chrome header with a centered icon + title,
-- over a see-through, blurred body of label/value rows. Sized from their text.
-- ---------------------------------------------------------------------
local function glassPanel(title: string, iconName: string, position: UDim2, anchor: Vector2?, minWidth: number?)
	local HEADER = 34
	local P = panel({
		Size = UDim2.fromOffset(minWidth or 180, 80), Position = position, AnchorPoint = anchor,
		Transparency = 1, Chrome = false, Shade = false, Radius = 8, ZIndex = 10,
	})
	local canvas = P.Canvas

	-- body starts under the header so its rounded top corners are hidden behind it
	local body = make("Frame", {
		Size = UDim2.new(1, 0, 1, -(HEADER - 8)), Position = UDim2.fromOffset(0, HEADER - 8),
		BackgroundColor3 = rgb(12, 12, 12), BackgroundTransparency = 0.35, Parent = canvas,
	}, { corner(8), stroke(rgb(46, 46, 46)) })
	local rows = make("Frame", {
		Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = body,
	}, { list(5), pad(18, 12, 11, 12) })
	acrylic(body, P.Group, P)

	local header = make("Frame", {
		Size = UDim2.new(1, 0, 0, HEADER), BackgroundColor3 = rgb(36, 36, 36), ZIndex = 2, Parent = canvas,
	}, { corner(8), chrome(86, 34), shade(0.72) })
	sheen(header, 12, 0.8)
	-- square off the bottom corners: a strip whose gradient matches that slice of the header's
	local from = 1 - (HEADER - 8) / HEADER * 0.28
	make("Frame", {
		Size = UDim2.new(1, 0, 0, 8), Position = UDim2.new(0, 0, 1, -8), BackgroundColor3 = rgb(36, 36, 36),
		BorderSizePixel = 0, ZIndex = 2, Parent = header,
	}, { make("UIGradient", { Color = ColorSequence.new(Color3.new(from, from, from), Color3.new(0.72, 0.72, 0.72)), Rotation = 90 }) })
	for _, x in { 0, 1 } do -- keep the side border running straight down past the squared corners
		make("Frame", {
			Size = UDim2.fromOffset(1, 8), AnchorPoint = Vector2.new(x, 0), Position = UDim2.new(x, 0, 1, -8),
			BackgroundColor3 = rgb(40, 40, 40), BorderSizePixel = 0, ZIndex = 2, Parent = header,
		})
	end

	-- icon on the left, title centered
	icon(iconName, 16, { Position = UDim2.new(0, 12, 0.5, -8), ImageColor3 = Theme.Text, ZIndex = 3, Parent = header })
	text({
		Size = UDim2.fromScale(1, 1), Text = title, TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = font(Weight.SemiBold), ZIndex = 3, Parent = header,
	})
	local count = text({
		Size = UDim2.fromOffset(30, HEADER), Position = UDim2.new(1, -42, 0, 0), TextXAlignment = Enum.TextXAlignment.Right, Text = "",
		TextColor3 = Theme.Muted, TextSize = 12, FontFace = font(Weight.Medium), ZIndex = 3, Parent = header,
	})
	-- thin accent line under the header, fading out at the ends
	local line = make("Frame", {
		Size = UDim2.new(1, -24, 0, 1), Position = UDim2.new(0, 12, 1, 0), BackgroundColor3 = Theme.AccentDim,
		BorderSizePixel = 0, ZIndex = 4, Parent = header,
	})
	make("UIGradient", { Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
	}), Parent = line })
	onAccent(function() tween(line, { BackgroundColor3 = Theme.AccentDim }) end)
	draggable(header, P.Root)

	P.Lines = {}
	P.Count = count
	function P:AddRow(name: string): (TextLabel, TextLabel)
		local row = make("Frame", { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = order(), Parent = rows })
		local left = text({ Size = UDim2.fromScale(1, 1), Text = name, TextColor3 = Theme.SubText, TextSize = 12, Parent = row })
		local right = text({
			Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Theme.Muted,
			TextSize = 12, FontFace = font(Weight.Medium), Parent = row,
		})
		table.insert(P.Lines, { left, right })
		return left, right
	end
	-- width from the widest label + value, height from the rows
	P:FitTo(function()
		local leftWidth, rightWidth = 0, 0
		for _, line in P.Lines do
			leftWidth = math.max(leftWidth, line[1].TextBounds.X)
			rightWidth = math.max(rightWidth, line[2].TextBounds.X)
		end
		local width = math.max(minWidth or 180, 24 + leftWidth + 32 + rightWidth)
		return Vector2.new(width, HEADER - 8 + unscale(rows.AbsoluteSize.Y))
	end)
	return P
end

-- hotkey list -----------------------------------------------------------
local HotkeyList
local function getHotkeyList()
	if HotkeyList then return HotkeyList end
	HotkeyList = glassPanel("Hotkeys", "keyboard", UDim2.fromOffset(16, 220), nil, 170)
	HotkeyList:SetVisible(true)
	return HotkeyList
end

function Library:SetHotkeysVisible(visible: boolean)
	getHotkeyList():SetVisible(visible)
end

-- short key names for the hotkey list: E, RShift, LCtrl, 1, Enter...
local KEY_SHORT = {
	LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl",
	LeftAlt = "LAlt", RightAlt = "RAlt", LeftSuper = "LWin", RightSuper = "RWin", Return = "Enter",
	Backspace = "Bksp", CapsLock = "Caps", PageUp = "PgUp", PageDown = "PgDn", Insert = "Ins", Delete = "Del",
	Escape = "Esc", Space = "Space", Zero = "0", One = "1", Two = "2", Three = "3", Four = "4",
	Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9",
}
local function keyName(key: Enum.KeyCode?): string
	if not key then return "None" end
	return KEY_SHORT[key.Name] or key.Name
end

local function hotkeyRow(name: string)
	local list = getHotkeyList()
	local label, keyLabel = list:AddRow((name:gsub("%s+[Kk]ey$", ""))) -- "Aim key" -> "Aim"
	list.Count.Text = tostring(#list.Lines)
	return function(key: Enum.KeyCode?, isActive: boolean)
		keyLabel.Text = keyName(key)
		tween(label, { TextColor3 = isActive and Theme.Text or Theme.SubText })
		tween(keyLabel, { TextColor3 = isActive and Theme.SubText or Theme.Muted })
	end
end

-- Extra: live diagnostics overlay (center-right, draggable) -----------
function Library:Extra()
	local Players = game:GetService("Players")
	local Stats = game:GetService("Stats")
	local P = glassPanel("Extra", "gauge", UDim2.new(1, -16, 0.5, 0), Vector2.new(1, 0.5), 200)
	local executor = "Unknown"
	pcall(function()
		local name, version = identifyexecutor()
		executor = version and `{name} {version}` or name
	end)

	local rows = {}
	for _, name in { "FPS", "Frame time", "Ping", "Memory", "Network", "Physics", "Players", "Server age", "Resolution", "Place version", "Executor", "Job" } do
		local _, value = P:AddRow(name)
		rows[name] = value
	end
	local function clock(seconds: number): string
		seconds = math.floor(seconds)
		local h, m, s = seconds // 3600, seconds // 60 % 60, seconds % 60
		return h > 0 and string.format("%d:%02d:%02d", h, m, s) or string.format("%d:%02d", m, s)
	end

	local frames, elapsed, worst = 0, 0, 0
	table.insert(steppers, function(dt)
		frames += 1
		elapsed += dt
		worst = math.max(worst, dt)
		if elapsed < 0.5 then return end
		local ok, ping = pcall(function() return Players.LocalPlayer:GetNetworkPing() end)
		local viewport = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.zero
		rows.FPS.Text = tostring(math.round(frames / elapsed))
		rows["Frame time"].Text = string.format("%.1f ms  (max %.1f)", elapsed / frames * 1000, worst * 1000)
		rows.Ping.Text = ok and `{math.round(ping * 1000)} ms` or "--"
		rows.Memory.Text = string.format("%.0f MB", Stats:GetTotalMemoryUsageMb())
		rows.Network.Text = string.format("%.1f / %.1f KB/s", Stats.DataSendKbps / 8, Stats.DataReceiveKbps / 8)
		rows.Physics.Text = string.format("%.0f Hz", workspace:GetRealPhysicsFPS())
		rows.Players.Text = `{#Players:GetPlayers()} / {Players.MaxPlayers}`
		rows["Server age"].Text = clock(workspace.DistributedGameTime)
		rows.Resolution.Text = `{math.round(viewport.X)} x {math.round(viewport.Y)}`
		rows["Place version"].Text = tostring(game.PlaceVersion)
		rows.Executor.Text = executor
		rows.Job.Text = game.JobId ~= "" and game.JobId:sub(1, 8) or "Studio"
		frames, elapsed, worst = 0, 0, 0
	end)
	P:SetVisible(true)
	return P
end

-- Watermark: top-center pill with brand / time / region / latency / game / fps segments
function Library:Watermark(brand: string?)
	local Players = game:GetService("Players")
	local P = panel({
		Size = UDim2.fromOffset(300, 36), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12),
		Radius = 9, ZIndex = 10, Color = rgb(14, 14, 14), Transparency = 0.3, Shade = false,
	})
	acrylic(P.Canvas, P.Group, P)
	local content = make("Frame", {
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 36), Position = UDim2.fromOffset(14, 0),
		BackgroundTransparency = 1, Parent = P.Canvas,
	}, { list(12, true) })

	local function hex(): string return "#" .. Theme.Accent:ToHex() end
	local function segment(iconName: string?, first: boolean?)
		if not first then
			make("Frame", { Size = UDim2.fromOffset(1, 14), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, LayoutOrder = order(), Parent = content })
		end
		local holder = make("Frame", {
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 36), BackgroundTransparency = 1,
			LayoutOrder = order(), Parent = content,
		}, { list(7, true) })
		if iconName then
			icon(iconName, 16, { ImageColor3 = Theme.SubText, LayoutOrder = 1, Parent = holder })
		end
		return text({
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 36), RichText = true, TextSize = 13,
			TextColor3 = first and Theme.Text or Theme.SubText, FontFace = font(first and Weight.SemiBold or Weight.Medium),
			LayoutOrder = 2, Parent = holder,
		})
	end

	local name = brand or "myronware"
	local brandLabel = segment(nil, true)
	local timeLabel = segment("clock")
	local regionLabel = segment("region")
	local pingLabel = segment("latency")
	local gameLabel = segment("game")
	local fpsLabel = segment("fps")

	local region, gameName = "--", "Loading"
	task.spawn(function()
		local ok, code = pcall(function()
			return game:GetService("LocalizationService"):GetCountryRegionForPlayerAsync(Players.LocalPlayer)
		end)
		if ok and code then region = code end
	end)
	task.spawn(function()
		local ok, info = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
		gameName = ok and info and info.Name or "Unknown"
		if #gameName > 22 then gameName = gameName:sub(1, 21) .. "..." end
	end)

	local fps = 0
	local function render()
		local accent = hex()
		local split = name:lower():find("ware", 1, true)
		brandLabel.Text = split and `{name:sub(1, split - 1)}<font color="{accent}">{name:sub(split)}</font>` or name
		local now = os.date("*t")
		local hour = now.hour % 12 == 0 and 12 or now.hour % 12
		timeLabel.Text = `{hour}:{string.format("%02d", now.min)} <font color="{accent}">{now.hour < 12 and "am" or "pm"}</font>`
		regionLabel.Text = region
		local ok, ping = pcall(function() return Players.LocalPlayer:GetNetworkPing() end)
		pingLabel.Text = ok and `{math.round(ping * 1000)}ms` or "--"
		gameLabel.Text = gameName
		fpsLabel.Text = `<font color="{accent}">{fps}</font> fps`
	end
	onAccent(render)

	local frames, elapsed = 0, 0
	table.insert(steppers, function(dt)
		frames += 1
		elapsed += dt
		if elapsed >= 0.5 then
			fps = math.round(frames / elapsed)
			frames, elapsed = 0, 0
			render()
		end
	end)
	render()
	-- width follows the text (tweened), growing/shrinking from the center
	P:FitTo(function() return Vector2.new(unscale(content.AbsoluteSize.X) + 28, 36) end)
	draggable(P.Canvas, P.Root)
	P:SetVisible(true)
	return P
end

-- Notifications: bottom-right, newest at the bottom, older ones pushed up --
local notifyStack
local notifyCards = {}
function Library:Notify(options: any)
	options = typeof(options) == "string" and { Text = options } or options or {}
	local W = 290
	if not notifyStack then
		notifyStack = make("Frame", {
			AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.new(0, W, 1, -120),
			BackgroundTransparency = 1, ZIndex = 60, Parent = gui,
		}, {
			make("UIListLayout", {
				Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom,
				HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})
		scaled(notifyStack)
		table.insert(escListeners, function(open: boolean)
			for card in notifyCards do tween(card, { GroupTransparency = open and 1 or 0 }, Motion.State) end
		end)
	end

	-- the slot grows (pushing older notifications up) while the card fades in
	local slot = make("Frame", {
		Size = UDim2.fromOffset(W, 0), BackgroundTransparency = 1, ClipsDescendants = true, LayoutOrder = order(), ZIndex = 60, Parent = notifyStack,
	})
	local card = make("CanvasGroup", {
		Size = UDim2.fromOffset(W, 60), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.Window, GroupTransparency = 1, ZIndex = 60, Parent = slot,
	}, { corner(8), chrome(), shade(0.8) })
	sheen(card, 12, 0.88)
	icon(options.Icon or "info", 16, {
		Position = UDim2.fromOffset(12, 12), ImageColor3 = options.IconColor or Theme.Text, ZIndex = 61, Parent = card,
	})
	text({
		Size = UDim2.new(1, -50, 0, 16), Position = UDim2.fromOffset(38, 12), Text = options.Title or "myronware",
		FontFace = font(Weight.SemiBold), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 61, Parent = card,
	})
	local body = text({
		Size = UDim2.new(1, -50, 0, 0), Position = UDim2.fromOffset(38, 31), AutomaticSize = Enum.AutomaticSize.Y,
		Text = options.Text or "", TextColor3 = Theme.SubText, TextSize = 12, TextWrapped = true, ZIndex = 61, Parent = card,
	})
	local progress = make("Frame", {
		Size = UDim2.new(1, 0, 0, 2), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1),
		BackgroundColor3 = Theme.AccentDim, BorderSizePixel = 0, ZIndex = 61, Parent = card,
	})
	local hit = hitbox(card, 62)
	notifyCards[card] = true

	local duration, gone = options.Duration or 4, false
	local function dismiss()
		if gone then return end
		gone = true
		notifyCards[card] = nil
		tween(card, { GroupTransparency = 1 }, Motion.Hover).Completed:Once(function()
			tween(slot, { Size = UDim2.fromOffset(W, 0) }, Motion.Layout).Completed:Once(function() slot:Destroy() end)
		end)
	end
	connect(hit.MouseButton1Click, dismiss)

	task.defer(function()
		local height = (options.Text and options.Text ~= "") and math.max(52, 31 + unscale(body.AbsoluteSize.Y) + 14) or 40
		card.Size = UDim2.fromOffset(W, height)
		tween(slot, { Size = UDim2.fromOffset(W, height) }, Motion.Layout)
		tween(card, { GroupTransparency = escMenuOpen and 1 or 0 }, Motion.State)
		TweenService:Create(progress, TweenInfo.new(duration, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()
		task.delay(duration, dismiss)
	end)
end

-- ---------------------------------------------------------------------
-- Section: anything that holds elements (groupboxes, parent toggles)
-- ---------------------------------------------------------------------
local Section = {}
Section.__index = Section

local function newSection(container: Instance, title: string?)
	return setmetatable({ Container = container, Title = title }, Section)
end

function Section:_row(height: number): Frame
	return make("Frame", { Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1, LayoutOrder = order(), Parent = self.Container })
end

function Section:Label(content: string)
	local label = text({ Size = UDim2.fromScale(1, 1), Text = content, TextColor3 = Theme.Muted, TextSize = 12, Parent = self:_row(16) })
	return { Set = function(_, value: string) label.Text = value end }
end

-- Button: no resizing; hover lightens, click flashes the dim accent. options.Icon adds a glyph,
-- options.Danger tints the glyph red (e.g. for destructive actions).
function Section:Button(content: string, callback: (() -> ())?, options: { Icon: string?, Danger: boolean? }?)
	options = options or {}
	local border = stroke()
	local hovering = false
	local button = make("TextButton", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Element, AutoButtonColor = false, Text = "", Parent = self:_row(28),
	}, { corner(6), border, shade(0.82) })
	local inner = make("Frame", {
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 28), AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0), BackgroundTransparency = 1, Parent = button,
	}, { list(7, true) })
	local glyph = options.Icon and icon(options.Icon, 16, {
		ImageColor3 = options.Danger and Theme.Danger or Theme.SubText, LayoutOrder = 1, Parent = inner,
	})
	local label = text({
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 28), Text = content, TextColor3 = Theme.SubText,
		FontFace = font(Weight.Medium), LayoutOrder = 2, Parent = inner,
	})
	local function rest(time: number?)
		tween(button, { BackgroundColor3 = hovering and Theme.ElementHover or Theme.Element }, time)
		tween(label, { TextColor3 = hovering and Theme.Text or Theme.SubText }, time)
		tween(border, { Color = hovering and Theme.StrokeHover or Theme.Stroke }, time)
		if glyph and not options.Danger then tween(glyph, { ImageColor3 = hovering and Theme.Text or Theme.SubText }, time) end
	end
	connect(button.MouseEnter, function() hovering = true; rest(Motion.Hover) end)
	connect(button.MouseLeave, function() hovering = false; rest(Motion.Hover) end)
	connect(button.MouseButton1Click, function()
		button.BackgroundColor3 = Theme.AccentDim
		border.Color = Theme.Accent:Lerp(Theme.Background, 0.3)
		label.TextColor3 = Theme.Text
		rest(0.5)
		if callback then task.spawn(callback) end
	end)
end

-- Pill-shaped color swatch, the exact size/shape of a toggle pill.
-- Left click opens the picker popover on it; right click opens copy/paste.
local function swatchControl(parent: Instance, title: string, options: { Default: Color3?, Alpha: number?, Flag: string?, Callback: ((Color3, number) -> ())? }?, label: TextLabel?, hitParent: Instance?)
	options = options or {}
	local border = stroke()
	local holder = make("Frame", {
		Size = UDim2.fromOffset(30, 16), BackgroundTransparency = 1, LayoutOrder = order(), ZIndex = 2, Parent = parent,
	}, { corner(8), border })
	checker(holder, 8, 6)
	local fill = make("Frame", { Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = holder }, { corner(8), shade(0.78) })
	local hit = hitbox(hitParent or holder, 4)

	local object = { Title = title, Color = options.Default or Color3.new(1, 1, 1), Alpha = options.Alpha or 1 }
	local function isOpen() return (Picker ~= nil and Picker.Target == object) end
	function object:_apply(color: Color3, alpha: number, silent: boolean?)
		self.Color, self.Alpha = color, alpha
		tween(fill, { BackgroundColor3 = color, BackgroundTransparency = 1 - alpha }, silent and 0 or 0.1)
		if options.Flag then Library.Flags[options.Flag] = color end
		if options.Callback and not silent then task.spawn(options.Callback, color, alpha) end
	end
	function object:_active(on: boolean)
		tween(border, { Color = on and Theme.StrokeHover or Theme.Stroke })
		if label then tween(label, { TextColor3 = on and Theme.Text or Theme.SubText }) end
	end
	function object:Set(color: Color3, alpha: number?)
		self:_apply(color, alpha or self.Alpha)
		if isOpen() then
			Picker.H, Picker.S, Picker.V = color:ToHSV()
			Picker.A = self.Alpha
			Picker:Sync(false)
		end
	end
	function object:Get() return self.Color, self.Alpha end

	connect(hit.MouseEnter, function() if not isOpen() then tween(border, { Color = Theme.StrokeHover }, Motion.Hover) end end)
	connect(hit.MouseLeave, function() if not isOpen() then tween(border, { Color = Theme.Stroke }, Motion.Hover) end end)
	connect(hit.MouseButton1Click, function() getPicker():Open(object, holder) end)
	connect(hit.MouseButton2Click, function() getContextMenu():Open(object) end)
	object:_apply(object.Color, object.Alpha, true)
	return object, holder
end

-- Pill toggle. The returned object is also a Section: add children with :Toggle/:Slider/...
-- and inline color swatches (left of the pill) with :AddColorPicker(options).
function Section:Toggle(content: string, options: { Default: boolean?, Flag: string?, Callback: ((boolean) -> ())? }?)
	options = options or {}
	local state = false
	local wrap = wrapper(self.Container)
	local row = make("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 1, Parent = wrap })
	local label = text({ Size = UDim2.new(1, -44, 1, 0), Text = content, TextColor3 = Theme.SubText, Parent = row })
	local hit = hitbox(row)
	-- right side: [swatches...][pill]
	local accessories = make("Frame", {
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 16), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5), BackgroundTransparency = 1, ZIndex = 2, Parent = row,
	}, { list(6, true) })
	connect(accessories:GetPropertyChangedSignal("AbsoluteSize"), function()
		label.Size = UDim2.new(1, -(unscale(accessories.AbsoluteSize.X) + 10), 1, 0)
	end)
	local pillStroke = stroke()
	local pill = make("Frame", {
		Size = UDim2.fromOffset(30, 16), BackgroundColor3 = Theme.Element, LayoutOrder = 1e6, ZIndex = 2, Parent = accessories,
	}, { corner(8), pillStroke, shade(0.7) })
	local knob = make("Frame", {
		Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
		BackgroundColor3 = Theme.Muted, ZIndex = 3, Parent = pill,
	}, { corner(5), shade(0.72) })

	local content
	local inner, setOpen = expander(wrap, function() return #content:GetChildren() > 2 end)
	make("Frame", { Size = UDim2.new(0, 1, 1, -8), Position = UDim2.fromOffset(4, 8), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = inner })
	content = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = inner }, { list(8), pad(8, 0, 0, 14) })

	local function set(value: boolean, instant: boolean?)
		state = value
		if options.Flag then Library.Flags[options.Flag] = value end
		local t = instant and 0 or Motion.State
		tween(pill, { BackgroundColor3 = value and Theme.AccentDim or Theme.Element }, t)
		tween(knob, { Position = UDim2.new(0, value and 17 or 3, 0.5, 0), BackgroundColor3 = value and Theme.Text or Theme.Muted }, t)
		tween(label, { TextColor3 = value and Theme.Text or Theme.SubText }, t)
		setOpen(value, instant)
		if options.Callback and not instant then task.spawn(options.Callback, value) end
	end
	onAccent(function() if state then tween(pill, { BackgroundColor3 = Theme.AccentDim }) end end)
	connect(hit.MouseEnter, function() tween(pillStroke, { Color = Theme.StrokeHover }, Motion.Hover) end)
	connect(hit.MouseLeave, function() tween(pillStroke, { Color = Theme.Stroke }, Motion.Hover) end)
	-- "Enabled" toggles are named after their section (e.g. "Aimbot")
	local title = content == "Enabled" and (self.Title or content) or content
	connect(hit.MouseButton1Click, function()
		set(not state)
		if Library.NotifyToggles then
			Library:Notify({
				Title = title, Text = state and "Enabled" or "Disabled",
				Icon = state and "check-circle" or "x-circle", IconColor = state and Theme.Text or Theme.Muted, Duration = 2.5,
			})
		end
	end)
	set(options.Default == true, true)

	local object = newSection(content, title)
	object.Set = function(_, value: boolean) set(value) end
	object.Get = function() return state end
	object.AddColorPicker = function(_, pickerOptions)
		pickerOptions = pickerOptions or {}
		return (swatchControl(accessories, pickerOptions.Title or content, pickerOptions))
	end
	return object
end

-- Slider: a gradient fill, no knob
function Section:Slider(content: string, options: { Min: number?, Max: number?, Default: number?, Step: number?, Suffix: string?, Flag: string?, Callback: ((number) -> ())? }?)
	options = options or {}
	local min, max, step = options.Min or 0, options.Max or 100, options.Step or 1
	local value = min
	local row = self:_row(30)
	local label = text({ Size = UDim2.new(1, -70, 0, 14), Text = content, TextColor3 = Theme.SubText, Parent = row })
	local valueLabel = text({
		Size = UDim2.new(0, 70, 0, 14), Position = UDim2.new(1, -70, 0, 0), TextXAlignment = Enum.TextXAlignment.Right,
		TextColor3 = Theme.Muted, TextSize = 12, FontFace = font(Weight.Medium), Parent = row,
	})
	local bar = make("Frame", { Size = UDim2.new(1, 0, 0, 6), Position = UDim2.fromOffset(0, 22), BackgroundColor3 = Theme.Element, Parent = row }, { corner(3), shade(0.75), chrome(62, 30) })
	local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.AccentDim, Parent = bar }, { corner(3), shade(0.6, 180) })
	local hit = hitbox(row)

	local function set(newValue: number, instant: boolean?)
		newValue = math.clamp(math.round(newValue / step) * step, min, max)
		local changed = newValue ~= value
		value = newValue
		if options.Flag then Library.Flags[options.Flag] = value end
		tween(fill, { Size = UDim2.fromScale((value - min) / (max - min), 1) }, instant and 0 or Motion.Hover)
		local shown = step < 1 and string.format("%.2f", value) or tostring(math.round(value))
		valueLabel.Text = `{shown}{options.Suffix or ""}`
		if changed and options.Callback and not instant then task.spawn(options.Callback, value) end
	end
	onAccent(function() tween(fill, { BackgroundColor3 = Theme.AccentDim }) end)

	local sliding, hovering = false, false
	local function refresh()
		local active = sliding or hovering
		tween(bar, { BackgroundColor3 = active and Theme.ElementHover or Theme.Element }, Motion.Hover)
		tween(label, { TextColor3 = active and Theme.Text or Theme.SubText }, Motion.Hover)
		tween(valueLabel, { TextColor3 = active and Theme.SubText or Theme.Muted }, Motion.Hover)
	end
	local function fromMouse()
		set(min + (max - min) * math.clamp((mouse().X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1))
	end
	connect(hit.MouseEnter, function() hovering = true; refresh() end)
	connect(hit.MouseLeave, function() hovering = false; refresh() end)
	connect(hit.InputBegan, function(input) if isClick(input) then sliding = true; refresh(); fromMouse() end end)
	connect(UserInputService.InputChanged, function(input) if sliding and isMove(input) then fromMouse() end end)
	connect(UserInputService.InputEnded, function(input) if sliding and isClick(input) then sliding = false; refresh() end end)

	set(options.Default or min, true)
	return { Set = function(_, v: number) set(v) end, Get = function() return value end }
end

function Section:Textbox(content: string, options: { Default: string?, Placeholder: string?, Flag: string?, Callback: ((string) -> ())? }?)
	options = options or {}
	local row = self:_row(46)
	local label = text({ Size = UDim2.new(1, 0, 0, 14), Text = content, TextColor3 = Theme.SubText, Parent = row })
	local border = stroke()
	local focused = false
	local box = make("TextBox", {
		Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 20), BackgroundColor3 = Theme.Element,
		Text = options.Default or "", PlaceholderText = options.Placeholder or "", PlaceholderColor3 = Theme.Muted,
		TextColor3 = Theme.Text, TextSize = 13, FontFace = font(), ClearTextOnFocus = false,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = row,
	}, { corner(6), border, shade(0.85), pad(0, 9, 0, 9) })
	connect(box.Focused, function()
		focused = true
		tween(border, { Color = Theme.AccentDim })
		tween(label, { TextColor3 = Theme.Text })
	end)
	connect(box.FocusLost, function()
		focused = false
		tween(border, { Color = Theme.Stroke })
		tween(label, { TextColor3 = Theme.SubText })
		if options.Flag then Library.Flags[options.Flag] = box.Text end
		if options.Callback then task.spawn(options.Callback, box.Text) end
	end)
	onAccent(function() if focused then border.Color = Theme.AccentDim end end)
	return { Set = function(_, v: string) box.Text = v end, Get = function() return box.Text end }
end

-- Keybind: click to rebind (Escape clears). Shows up in the hotkey list;
-- Mode "Toggle" flips the active state on press, "Hold" while held.
function Section:Keybind(content: string, options: { Default: Enum.KeyCode?, Mode: string?, List: boolean?, Flag: string?, Callback: ((Enum.KeyCode?) -> ())? }?)
	options = options or {}
	local key, listening, active = options.Default, false, false
	local mode = options.Mode or "Toggle"
	local row = self:_row(20)
	local label = text({ Size = UDim2.new(1, -90, 1, 0), Text = content, TextColor3 = Theme.SubText, Parent = row })
	local border = stroke()
	local box = make("TextButton", {
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 18), AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5), BackgroundColor3 = Theme.Element, AutoButtonColor = false,
		TextColor3 = Theme.SubText, TextSize = 12, FontFace = font(Weight.Medium), Parent = row,
	}, { corner(5), border, shade(0.85), pad(0, 8, 0, 8) })
	local entry = options.List ~= false and hotkeyRow(content) or nil

	local function show()
		box.Text = listening and "..." or (key and key.Name or "None")
		tween(border, { Color = listening and Theme.StrokeHover or Theme.Stroke })
		tween(label, { TextColor3 = (listening or active) and Theme.Text or Theme.SubText })
		if entry then entry(key, active) end
	end
	connect(box.MouseButton1Click, function() listening = true; show() end)
	connect(UserInputService.InputBegan, function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if listening then
			listening = false
			key = input.KeyCode ~= Enum.KeyCode.Escape and input.KeyCode or nil
			if options.Flag then Library.Flags[options.Flag] = key end
			if options.Callback then task.spawn(options.Callback, key) end
			show()
		elseif key and input.KeyCode == key and not processed and entry then
			active = if mode == "Hold" then true else not active
			show()
		end
	end)
	connect(UserInputService.InputEnded, function(input)
		if mode == "Hold" and key and input.KeyCode == key and active then
			active = false
			show()
		end
	end)
	show()
	return { Get = function() return key, active end }
end

-- Dropdown: the list is an overlay above the UI that tweens down/up
function Section:Dropdown(content: string, options: { Values: { string }, Default: any?, Multi: boolean?, Flag: string?, Callback: ((any) -> ())? })
	local values, multi = options.Values or {}, options.Multi == true
	local selected, items, open = {}, {}, false
	if multi then
		for _, v in options.Default or {} do selected[v] = true end
	elseif options.Default or values[1] then
		selected[options.Default or values[1]] = true
	end

	local row = self:_row(46)
	local label = text({ Size = UDim2.new(1, 0, 0, 14), Text = content, TextColor3 = Theme.SubText, Parent = row })
	local border = stroke()
	local box = make("Frame", { Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 20), BackgroundColor3 = Theme.Element, Parent = row }, { corner(6), border, shade(0.85) })
	local display = text({ Size = UDim2.new(1, -36, 1, 0), Position = UDim2.fromOffset(9, 0), TextColor3 = Theme.SubText, TextTruncate = Enum.TextTruncate.AtEnd, Parent = box })
	local chevron = icon("chevron", 12, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -15, 0.5, 0), Parent = box })
	local hit = hitbox(box)

	local ITEM, GAP, PADDING = 24, 2, 4
	local fullHeight = #values * ITEM + math.max(#values - 1, 0) * GAP + PADDING * 2
	local height = make("NumberValue", { Value = 0 })
	local menu = make("CanvasGroup", {
		Size = UDim2.fromOffset(0, 0), BackgroundColor3 = Theme.Element, GroupTransparency = 1,
		Visible = false, Active = true, ZIndex = 30, Parent = gui,
	}, { corner(6), chrome(70, 34), shade(0.85) })
	scaled(menu)
	local itemList = make("Frame", {
		Size = UDim2.new(1, 0, 0, fullHeight), BackgroundTransparency = 1, Parent = menu,
	}, { list(GAP), pad(PADDING, PADDING, PADDING, PADDING) })

	local function follow()
		local p = toGui(box.AbsolutePosition)
		menu.Position = UDim2.fromOffset(p.X, p.Y + box.AbsoluteSize.Y + 4 * Library.Scale)
		menu.Size = UDim2.fromOffset(unscale(box.AbsoluteSize.X), height.Value)
	end
	table.insert(steppers, function() if menu.Visible then follow() end end)

	local function current(): { string }
		local names = {}
		for _, v in values do
			if selected[v] then table.insert(names, v) end
		end
		return names
	end
	local function refresh()
		local names = current()
		for v, item in items do
			local on = selected[v] == true
			tween(item.Label, { TextColor3 = on and Theme.Text or Theme.SubText }, Motion.Hover)
			tween(item.Check, { ImageTransparency = on and 0 or 1 }, Motion.Hover)
		end
		display.Text = #names > 0 and table.concat(names, ", ") or "None"
		local result = if multi then names else names[1]
		if options.Flag then Library.Flags[options.Flag] = result end
		return result
	end

	local closeFn
	local function setOpen(value: boolean)
		if open == value then return end
		open = value
		if value then
			closePopups(closeFn)
			menu.Visible = true
			follow()
		end
		tween(menu, { GroupTransparency = value and 0 or 1 }, value and Motion.State or Motion.Hover)
		tween(height, { Value = value and fullHeight or 0 }, value and Motion.Layout or Motion.State).Completed:Once(function()
			if not open then menu.Visible = false end
		end)
		tween(chevron, { Rotation = value and 180 or 0, ImageColor3 = value and Theme.Text or Theme.SubText })
		tween(border, { Color = value and Theme.StrokeHover or Theme.Stroke })
		tween(label, { TextColor3 = value and Theme.Text or Theme.SubText })
	end
	closeFn = function() setOpen(false) end
	popups[closeFn] = true

	for _, v in values do
		local item = make("TextButton", {
			Size = UDim2.new(1, 0, 0, ITEM), BackgroundColor3 = Theme.ElementHover, BackgroundTransparency = 1,
			AutoButtonColor = false, Text = "", LayoutOrder = order(), Parent = itemList,
		}, { corner(4) })
		local itemLabel = text({ Size = UDim2.new(1, -30, 1, 0), Position = UDim2.fromOffset(8, 0), Text = v, TextColor3 = Theme.SubText, Parent = item })
		local check = icon("check", 12, {
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), ImageColor3 = Theme.Text, ImageTransparency = 1, Parent = item,
		})
		items[v] = { Label = itemLabel, Check = check }
		connect(item.MouseEnter, function() tween(item, { BackgroundTransparency = 0 }, Motion.Hover) end)
		connect(item.MouseLeave, function() tween(item, { BackgroundTransparency = 1 }, Motion.Hover) end)
		connect(item.MouseButton1Click, function()
			if multi then
				selected[v] = not selected[v] or nil
			else
				selected = { [v] = true }
				setOpen(false)
			end
			local result = refresh()
			if options.Callback then task.spawn(options.Callback, result) end
		end)
	end
	connect(hit.MouseButton1Click, function() setOpen(not open) end)
	connect(UserInputService.InputBegan, function(input)
		if open and isClick(input) and not inside(menu) and not inside(box) then setOpen(false) end
	end)
	refresh()
	return { Get = function() return if multi then current() else current()[1] end }
end

-- Color picker row: label + pill swatch. Left click opens the picker, right click copy/paste.
function Section:ColorPicker(content: string, options: { Default: Color3?, Alpha: number?, Flag: string?, Callback: ((Color3, number) -> ())? }?)
	local row = self:_row(20)
	local label = text({ Size = UDim2.new(1, -44, 1, 0), Text = content, TextColor3 = Theme.SubText, Parent = row })
	local object, holder = swatchControl(row, content, options, label, row)
	holder.AnchorPoint = Vector2.new(1, 0.5)
	holder.Position = UDim2.fromScale(1, 0.5)
	return object
end

-- ---------------------------------------------------------------------
-- Window
-- ---------------------------------------------------------------------
function Library:CreateWindow()
	local W, H, TOP = WINDOW.X, WINDOW.Y, 52
	local mainPanel = panel({
		Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Transparency = 1, Shade = false, Radius = 10, Shadow = 0.5, ZIndex = 1,
	})
	local main = mainPanel.Root
	Library.MainFrame = main
	local body = mainPanel.Canvas
	-- solid top (tab bar) + a very slightly see-through, blurred content area underneath.
	-- The content fill starts under the top fill so its rounded top corners stay hidden.
	local contentFill = make("Frame", {
		Size = UDim2.new(1, 0, 1, -(TOP - 10)), Position = UDim2.fromOffset(0, TOP - 10), BackgroundColor3 = rgb(22, 22, 22),
		BackgroundTransparency = 0.1, ZIndex = 0, Parent = body,
	}, { corner(10), shade(0.86) })
	make("Frame", { -- created after the content fill, so it draws on top of it
		Size = UDim2.new(1, 0, 0, TOP + 1), BackgroundColor3 = Theme.Window, ZIndex = 0, Parent = body,
	}, { corner(10), shade(0.9) })
	acrylic(contentFill, mainPanel.Group, mainPanel)
	sheen(body, 16, 0.86)

	-- tab bar: segmented container, the highlight slides as one piece
	local top = make("Frame", { Size = UDim2.new(1, 0, 0, TOP), BackgroundTransparency = 1, Parent = body })
	local tabs = make("Frame", {
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 32), Position = UDim2.fromOffset(12, 10),
		BackgroundColor3 = rgb(20, 20, 20), Parent = top,
	}, { corner(8), chrome(30, 56), shade(0.85), pad(0, 3, 0, 0) })
	local highlight = make("Frame", {
		Size = UDim2.fromOffset(0, 26), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = rgb(48, 48, 48), Parent = tabs,
	}, { corner(6), chrome(100, 38), shade(0.68) })
	sheen(highlight, 6, 0.7)
	local buttons = make("Frame", {
		AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 26), Position = UDim2.fromOffset(3, 3),
		BackgroundTransparency = 1, ZIndex = 2, Parent = tabs,
	}, { list(2, true) })
	make("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, TOP), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = body })

	local content = make("Frame", {
		Size = UDim2.new(1, -24, 1, -(TOP + 22)), Position = UDim2.fromOffset(12, TOP + 11),
		BackgroundTransparency = 1, ClipsDescendants = true, Parent = body,
	})

	draggable(top, main)

	-- open/close: the whole window fades in/out
	local visible = false
	local function setVisible(value: boolean)
		visible = value
		if not value then closePopups() end
		mainPanel:SetVisible(value)
	end
	connect(UserInputService.InputBegan, function(input, processed)
		if not processed and input.KeyCode == Library.ToggleKey then setVisible(not visible) end
	end)
	task.defer(setVisible, true)

	local Window = { Tabs = {}, Active = nil, Main = main }
	function Window:SetVisible(value: boolean) setVisible(value) end

	local function moveHighlight(button: GuiObject, instant: boolean?)
		local x = unscale(button.AbsolutePosition.X - tabs.AbsolutePosition.X)
		local w = unscale(button.AbsoluteSize.X)
		tween(highlight, { Position = UDim2.fromOffset(x, 3), Size = UDim2.fromOffset(w, 26) }, instant and 0 or Motion.Layout)
	end

	-- smooth wheel scrolling for a column
	local function smoothScroll(frame: ScrollingFrame, page: Frame)
		local target = 0
		local function maxScroll(): number
			return math.max(frame.AbsoluteCanvasSize.Y - frame.AbsoluteWindowSize.Y, 0)
		end
		connect(UserInputService.InputChanged, function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseWheel or not (visible and page.Visible) then return end
			if not inside(frame) then return end
			target = math.clamp(target - input.Position.Z * 80, 0, maxScroll())
		end)
		table.insert(steppers, function(dt)
			target = math.min(target, maxScroll())
			local y = frame.CanvasPosition.Y
			if math.abs(target - y) > 0.2 then
				frame.CanvasPosition = Vector2.new(0, y + (target - y) * (1 - math.exp(-dt * 14)))
			end
		end)
	end

	function Window:CreateTab(name: string, iconName: string?)
		local tabButton = make("TextButton", {
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 26), BackgroundTransparency = 1, AutoButtonColor = false,
			Text = "", LayoutOrder = order(), ZIndex = 2, Parent = buttons,
		}, { pad(0, 12, 0, 11), list(6, true) })
		local tabIcon = icon(iconName or "", 16, { ZIndex = 2, LayoutOrder = 1, Visible = iconName ~= nil, Parent = tabButton })
		local tabLabel = text({
			AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 26), Text = name, TextColor3 = Theme.SubText,
			FontFace = font(Weight.Bold), ZIndex = 2, LayoutOrder = 2, Parent = tabButton,
		}, { pad(0, 0, 2, 0) })
		local function color(c: Color3, time: number?)
			tween(tabLabel, { TextColor3 = c }, time)
			tween(tabIcon, { ImageColor3 = c }, time)
		end

		local page = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = content })
		local function column(right: boolean): ScrollingFrame
			local frame = make("ScrollingFrame", {
				Size = UDim2.new(0.5, -5, 1, 0), Position = right and UDim2.new(0.5, 5, 0, 0) or UDim2.new(),
				BackgroundTransparency = 1, BorderSizePixel = 0, ScrollingEnabled = false,
				ScrollBarThickness = 2, ScrollBarImageColor3 = Theme.Muted, ScrollBarImageTransparency = 0.4,
				AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = page,
			}, { list(10), pad(1, 1, 1, 1) })
			smoothScroll(frame, page)
			return frame
		end
		local columns = { Left = column(false), Right = column(true) }

		local Tab = { TabButton = tabButton, Page = page, SetColor = color }

		-- pages slide left/right like a carousel
		function Tab:Select(instant: boolean?)
			if Window.Active == Tab then return end
			closePopups()
			local previous = Window.Active
			local width = W - 24
			local dir = previous and (table.find(Window.Tabs, Tab) > table.find(Window.Tabs, previous) and 1 or -1) or 0
			Window.Active = Tab
			if previous then
				previous.SetColor(Theme.SubText)
				tween(previous.Page, { Position = UDim2.fromOffset(-dir * width, 0) }, Motion.Page).Completed:Once(function()
					if Window.Active ~= previous then previous.Page.Visible = false end
				end)
			end
			page.Position = UDim2.fromOffset(dir * width, 0)
			page.Visible = true
			tween(page, { Position = UDim2.new() }, instant and 0 or Motion.Page)
			color(Theme.Text)
			task.defer(moveHighlight, tabButton, instant)
		end

		connect(tabButton.MouseEnter, function() if Window.Active ~= Tab then color(rgb(185, 185, 185), Motion.Hover) end end)
		connect(tabButton.MouseLeave, function() if Window.Active ~= Tab then color(Theme.SubText, Motion.Hover) end end)
		connect(tabButton.MouseButton1Click, function() Tab:Select() end)

		function Tab:AddGroupbox(side: "Left" | "Right", title: string)
			local holder = make("Frame", {
				Size = UDim2.new(1, -6, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Theme.Groupbox,
				LayoutOrder = order(), Parent = columns[side] or columns.Left,
			}, { corner(7), chrome(64, 32), shade(0.85) })
			sheen(holder, 12, 0.9)
			text({ Size = UDim2.new(1, -24, 0, 30), Position = UDim2.fromOffset(12, 0), Text = title, FontFace = font(Weight.SemiBold), Parent = holder })
			make("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 30), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = holder })
			local container = make("Frame", {
				Size = UDim2.new(1, 0, 0, 0), Position = UDim2.fromOffset(0, 31), AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1, Parent = holder,
			}, { list(8), pad(10, 12, 12, 12) })
			return newSection(container, title)
		end

		table.insert(Window.Tabs, Tab)
		if #Window.Tabs == 1 then Tab:Select(true) end
		return Tab
	end

	return Window
end

return Library
