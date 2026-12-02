function Initialize-DimoboxPlugin($Api) {
    $Api.Commands['web'] = [pscustomobject]@{
        Title = 'WebSearch'; Description = 'Мгновенный ответ DuckDuckGo: /web запрос'
        Handler = { param($Text)
            if (-not $Text.Trim()) { return 'Укажите запрос: /web что такое кварк' }
            $url = 'https://api.duckduckgo.com/?format=json&no_html=1&q=' + [uri]::EscapeDataString($Text)
            try {
                $r = Invoke-RestMethod -Uri $url -TimeoutSec 15 -Headers @{ 'User-Agent' = 'Dimobox-Mod/1.0' }
                $ans = if ($r.AbstractText) { $r.AbstractText } elseif ($r.Answer) { $r.Answer } else { 'Мгновенного ответа нет.' }
                $src = if ($r.AbstractURL) { "`nИсточник: $($r.AbstractURL)" } else { '' }
                $rel = ($r.RelatedTopics | Where-Object { $_.FirstURL } | Select-Object -First 3 | ForEach-Object { "`n- $($_.Text) — $($_.FirstURL)" }) -join ''
                "$ans$src`n$rel"
            } catch { "Ошибка запроса: $($_.Exception.Message)" }
        }
    }
}
Export-ModuleMember -Function Initialize-DimoboxPlugin
