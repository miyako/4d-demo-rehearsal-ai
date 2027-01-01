Class constructor
	This.util:=cs.AcademyUtil.new()
	
Function parseNagerHolidays($raw : Variant) : Object
	var $res : Object:=New object("valid"; False; "provider"; "Nager.Date"; "holidays"; New collection; "error"; "")
	var $rows : Collection:=Null
	If (Value type($raw)=Is collection)
		$rows:=$raw
	Else
		If (Value type($raw)=Is text)
			Try
				var $parsed : Variant:=JSON Parse(String($raw))
				If (Value type($parsed)=Is collection)
					$rows:=$parsed
				End if
			Catch
				$res.error:="Nager payload is not JSON"
				return $res
			End try
		End if
	End if
	If ($rows=Null)
		$res.error:="Nager payload is not a collection"
		return $res
	End if
	var $item : Object
	For each ($item; $rows)
		If (($item.date#Null) & ($item.name#Null))
			$res.holidays.push(New object("date"; String($item.date); "name"; String($item.name); "localName"; This.util.safeText($item.localName); "global"; Bool($item.global)))
		End if
	End for each
	$res.valid:=($res.holidays.length>0)
	If (Not(Bool($res.valid)))
		$res.error:="No holiday rows with date and name"
	End if
	return $res
	
Function parseNominatim($raw : Variant) : Object
	var $res : Object:=New object("valid"; False; "provider"; "Nominatim"; "error"; "")
	var $rows : Collection:=Null
	If (Value type($raw)=Is collection)
		$rows:=$raw
	Else
		If (Value type($raw)=Is text)
			Try
				var $parsed : Variant:=JSON Parse(String($raw))
				If (Value type($parsed)=Is collection)
					$rows:=$parsed
				End if
			Catch
				$res.error:="Nominatim payload is not JSON"
				return $res
			End try
		End if
	End if
	If (($rows=Null) | ($rows.length=0) | ($rows[0].lat=Null) | ($rows[0].lon=Null))
		$res.error:="Nominatim payload missing lat/lon"
		return $res
	End if
	$res.valid:=True
	$res.latitude:=Num($rows[0].lat)
	$res.longitude:=Num($rows[0].lon)
	$res.displayName:=This.util.safeText($rows[0].display_name)
	return $res
	
Function parseOpenMeteo($raw : Object) : Object
	var $res : Object:=New object("valid"; False; "provider"; "Open-Meteo"; "error"; "")
	If (($raw=Null) | ($raw.current=Null) | ($raw.current.temperature_2m=Null))
		$res.error:="Missing current.temperature_2m"
		return $res
	End if
	$res.valid:=True
	$res.temperatureC:=Round(Num($raw.current.temperature_2m); 1)
	$res.precipitation:=($raw.current.precipitation#Null) ? Num($raw.current.precipitation) : 0
	$res.weatherCode:=($raw.current.weather_code#Null) ? Num($raw.current.weather_code) : 0
	var $advice : Text:="Courtyard usable"
	If ((Num($res.precipitation)>=0.5) | (Num($res.weatherCode)>=51))
		$advice:="Move courtyard recital indoors"
	End if
	$res.advice:=$advice
	return $res
	
Function fetchLive($provider : Text; $url : Text; $cacheKey : Text) : Object
	var $res : Object:=New object("provider"; $provider; "sourceUrl"; $url; "mode"; "offline-unavailable"; "valid"; False; "retrievedAtISO"; This.util.nowISO(); "liveError"; "")
	Try
		var $opts : Object:=New object("method"; "GET"; "timeout"; 8; "headers"; New object("User-Agent"; "NorthbankRehearsal/1.0 (academy administration demo)"; "Accept"; "application/json"))
		var $req : 4D.HTTPRequest:=4D.HTTPRequest.new($url; $opts)
		$req.wait(8)
		If (($req.terminated) & ($req.response#Null) & ($req.response.status=200))
			var $body : Variant:=$req.response.body
			var $text : Text:=""
			If (Value type($body)=Is text)
				$text:=String($body)
			Else
				If (Value type($body)=Is object)
					$text:=JSON Stringify($body)
				Else
					If (Value type($body)=Is collection)
						$text:=JSON Stringify($body)
					End if
				End if
			End if
			$res.mode:="live"
			$res.valid:=(Length($text)>2)
			$res.payloadText:=$text
			$res.httpStatus:=200
			This._snapshot($provider; $cacheKey; $url; 200; $text; Bool($res.valid))
		Else
			$res.liveError:=($req.response#Null) ? ("HTTP "+String($req.response.status)) : "No HTTP response"
			$res.httpStatus:=($req.response#Null) ? Num($req.response.status) : 0
		End if
	Catch
		$res.liveError:="HTTP request failed"
	End try
	If (Not(Bool($res.valid)))
		var $cached : cs.ApiSnapshotsEntity:=ds.ApiSnapshots.query("providerName = :1 AND cacheKey = :2"; $provider; $cacheKey).orderBy("ID desc").first()
		If ($cached#Null)
			$res.mode:="cached-fallback"
			$res.payloadText:=String($cached.payloadText)
			$res.valid:=Bool($cached.validFlag)
			$res.retrievedAtISO:=String($cached.retrievedAtISO)
		End if
	End if
	return $res
	
Function importPublicHolidays($year : Integer) : Object
	var $url : Text:="https://date.nager.at/api/v3/PublicHolidays/"+String($year)+"/GB"
	var $live : Object:=This.fetchLive("Nager.Date"; $url; "GB-"+String($year))
	If (Not(Bool($live.valid)))
		$live.imported:=0
		return $live
	End if
	var $parsed : Object:=This.parseNagerHolidays($live.payloadText)
	If (Not(Bool($parsed.valid)))
		$parsed.mode:=String($live.mode)
		return $parsed
	End if
	var $imported : Integer:=0
	var $h : Object
	For each ($h; $parsed.holidays)
		If (Bool($h.global))
			var $code : Text:="NAGER-"+Replace string(String($h.date); "-"; "")
			If (ds.Closures.query("closureCode = :1"; $code).first()=Null)
				var $row : cs.ClosuresEntity:=ds.Closures.new()
				$row.closureCode:=$code
				$row.locationID:=0
				$row.startDate:=Date(String($h.date))
				$row.endDate:=Date(String($h.date))
				$row.reasonText:=String($h.name)
				$row.sourceName:="Nager.Date"
				var $st : Object:=$row.save()
				If (Bool($st.success))
					$imported:=$imported+1
				End if
			End if
		End if
	End for each
	$parsed.mode:=String($live.mode)
	$parsed.imported:=$imported
	$parsed.success:=True
	return $parsed
	
Function geocodeLocation($locationID : Integer) : Object
	var $loc : cs.LocationsEntity:=ds.Locations.get($locationID)
	If ($loc=Null)
		return This.util.fail("Location not found")
	End if
	var $q : Text:=String($loc.addressLine)+", "+String($loc.city)+", "+String($loc.postcode)
	var $url : Text:="https://nominatim.openstreetmap.org/search?format=json&limit=1&q="+Replace string($q; " "; "+")
	var $live : Object:=This.fetchLive("Nominatim"; $url; String($loc.locationCode))
	If (Not(Bool($live.valid)))
		return $live
	End if
	var $parsed : Object:=This.parseNominatim($live.payloadText)
	$parsed.mode:=String($live.mode)
	If (Bool($parsed.valid))
		$loc.latitude:=Num($parsed.latitude)
		$loc.longitude:=Num($parsed.longitude)
		$loc.geocodeSource:="Nominatim"
		$loc.geocodedAtISO:=This.util.nowISO()
		$loc.save()
	End if
	return $parsed
	
Function courtyardForecast($locationID : Integer) : Object
	var $loc : cs.LocationsEntity:=ds.Locations.get($locationID)
	If ($loc=Null)
		return This.util.fail("Location not found")
	End if
	var $url : Text:="https://api.open-meteo.com/v1/forecast?latitude="+String(Num($loc.latitude))+"&longitude="+String(Num($loc.longitude))+"&current=temperature_2m,precipitation,weather_code&forecast_days=1&timezone=Europe%2FLondon"
	var $live : Object:=This.fetchLive("Open-Meteo"; $url; String($loc.locationCode)+"-courtyard")
	If (Not(Bool($live.valid)))
		$live.advice:="Weather unavailable; keep the indoor room as the plan"
		return $live
	End if
	var $raw : Object:=Null
	Try
		$raw:=JSON Parse(String($live.payloadText))
	Catch
		$live.valid:=False
		$live.liveError:="Open-Meteo JSON parse failed"
		return $live
	End try
	var $parsed : Object:=This.parseOpenMeteo($raw)
	$parsed.mode:=String($live.mode)
	$parsed.locationCode:=String($loc.locationCode)
	return $parsed
	
Function _snapshot($provider : Text; $key : Text; $url : Text; $status : Integer; $payload : Text; $valid : Boolean)
	var $row : cs.ApiSnapshotsEntity:=ds.ApiSnapshots.new()
	$row.providerName:=$provider
	$row.cacheKey:=$key
	$row.sourceUrl:=$url
	$row.retrievedAtISO:=This.util.nowISO()
	$row.httpStatus:=$status
	$row.payloadText:=$payload
	$row.validFlag:=$valid
	$row.save()
