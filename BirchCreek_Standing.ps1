$cookieKey = "ASPSESSIONIDQQBQAACB"
$cookieValue  = "NMDNPOEBBFGNOBLGNFAJFAKM"
$today = Get-Date -Format "yyyy-MM-dd"


try{
    $final_output = Join-Path -Path [Environment]::GetFolderPath("Desktop") -ChildPath "Birch_Creek_$today.csv" -ErrorAction Stop
}catch{
    $desktop = Join-Path -Path $HOME -ChildPath "Desktop"
    $final_output = Join-Path -Path $desktop -ChildPath "Birch_Creek_$today.csv"
}


function Get_Member_Numbers{
    $landingUrl = "http://www.membergolfonline.com/golf/web/webCalendar.asp?courseid=3"
    $uri = "http://www.membergolfonline.com/golf/Web/webMemberList.asp"

    $session = New-Object Microsoft.PowerShell.Commands.WebRequestSession
    Invoke-WebRequest -Uri $landingUrl -WebSession $session | Out-Null

    $response = Invoke-WebRequest -Uri $uri -WebSession $session -MaximumRedirection 5
 
    $pattern = "(?s)viewMember\('(?<memberNumber>\d\d\d\d\d)'\)"
    $memberNumbersMatches = [regex]::Matches($response,$pattern)

    $memberNumbers = @()
    foreach($match in $memberNumbersMatches){
        $memberNumbers += $match.Groups["memberNumber"].Value
    }
    return $memberNumbers
}


function Get_HTML_Content{
    param([string]$memberNumber)

    $uri = "http://www.membergolfonline.com/golf/Web/popupWebMember.asp?courseid=3&memberid=$memberNumber"
    $headers = @{
        "Cookie" = "$cookieKey=$cookieValue"
    }

    $response = Invoke-WebRequest -Uri $uri -Headers $headers -MaximumRedirection 5
    $player_name = Get_Player_Name -HTML $response.Content 
 
    $pattern = "(?s)<table.*?>(?<html>.*)<\/table>"
    $HTML = [regex]::Match($response.Content,$pattern)
    $mymatch = $HTML.Groups["html"].Value

    return  $mymatch,$player_name
}

function Get_Player_Name{
    param([string]$HTML)

    $pattern_name = "(?s)<title>(?<name>.*)<\/title>"
    $title_match = [regex]::Match($HTML,$pattern_name)
    return $title_match.Groups["name"].Value
}

function Get_Tables{
    param([string]$html)
    $pattern = "(?s)<table.*?>.*?<\/table>"
    $table_matches = [regex]::Matches($html,$pattern)
    return $table_matches| Select-Object -First 2 | ForEach-Object {$_.Value}
}

function Get_Rows{
    param([string]$table)
    $pattern = "(?s)<tr.*?>(?<allrows>.*?)<\/tr>" 
    $rows = [regex]::Matches($table,$pattern)
    return $rows | ForEach-Object {$_.Value}
}

function Get_Row_Values{
    param([string]$row)
    $pattern = "(?s)<td.*?>(?<cellValue>.*?)<\/td>"
    $cellmatches = [regex]::Matches($row,$pattern)
    return $cellmatches   |ForEach-Object {$_.Groups["cellValue"].Value.Trim()}
}   


$memberNumberList = Get_Member_Numbers

$count = 0
foreach($number in $memberNumberList){

    $content = Get_HTML_Content -memberNumber $number
    $HTML_Content =$content[0]
    $player_name= $content[1]
   
    $Tables =  Get_Tables -html $HTML_Content

    foreach($table in $tables){
       
        $rows = Get_Rows -table $table
        $newrow  = @()
        foreach($row in $rows){

            $rowData = Get_Row_Values -row $row 

            if ($null -eq $rowData -or $rowData.Count -lt 15 ) {
                # Write-Warning "Skipping row due to missing or incomplete data"

                continue
            }

            if($rowData[0] -eq "Date"){
                continue
            }

            $newrow = [PSCustomObject]@{
                Date = $rowData[0]
                Course = $rowData[1]
                Handicap= $rowData[2]
                Hole1 = $rowData[3]
                Hole2 = $rowData[4]
                Hole3 = $rowData[5]
                Hole4 = $rowData[6]
                Hole5 = $rowData[7]
                Hole6 = $rowData[8]
                Hole7 = $rowData[9]
                Hole8 = $rowData[10]
                Hole9 = $rowData[11]
                Name = $player_name
            }

            if(-not (Test-Path $final_output) ){
                $newrow |Export-Csv -Path $final_output -NoTypeInformation
            }else{
                $newrow | Export-Csv -Path $final_output -Append -NoTypeInformation 
            }            
        }


      
    }
$count = $count + 1
Write-Host "$count / $($memberNumberList.Count)"
}

