$landingUrl = "http://www.membergolfonline.com/golf/web/webCalendar.asp?courseid=3"

# $response = Invoke-WebRequest -Uri $landingUrl -Headers $headers -MaximumRedirection 5
# $response.Content | Out-File -FilePath "output.html"

$session = New-Object Microsoft.PowerShell.Commands.WebRequestSession
$res = Invoke-WebRequest -Uri $landingUrl -WebSession $session 

# $res.Content | Out-File "Here.html"

# # Show all cookies in the session
# $session.Cookies.GetCookies($landingUrl).Name
# $session.Cookies.GetCookies($landingUrl).Value
