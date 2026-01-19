<?php
// Error handling
if ($stmt === false) {
    die(formatErrors(sqlsrv_errors()));
}

$stmt = sqlsrv_query($conn, $tsql);
$row_number=0;
print("<table>");
while ($row = sqlsrv_fetch_array($stmt, SQLSRV_FETCH_ASSOC)) 
{
    if($row_number==0)
    {
        print("<thead><tr>");
        foreach ($row as $key => $value) 
        {
            print("<th>".$key."</th>");
        }
        print("</tr></thead>");
        print("<tbody>");
    }
    
    print("<tr>");
    foreach ($row as $key => $value) 
    {
        $text=$row[$key];
        if($text)
        {
            $text=str_replace("Γäó","™",$text);
            $text=str_replace("ΓÇö","'",$text);
            $text=str_replace("2026","2024",$text);
            $text=str_replace(" | ","<br>",$text);
        }
        print("<td>".$text."</td>");
    }
    print("</tr>");
    $row_number+=1;
}
print("</tbody></table>");

sqlsrv_free_stmt($stmt);
?>