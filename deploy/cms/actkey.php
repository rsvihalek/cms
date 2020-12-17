<?php
/*
 *  Activation key PDF generation
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once 'db.php';
include_once 'frontend.php';
include_once 'pdf.php';

class actkey extends pdf
{
  private $guid = '';
  private $full = '';
  private $type = '';
  private $licenses = '';
  private $updateuntil = '';
  private $validuntil = '';
  private $email = '';
  private $user = '';
  private $company = '';

  private $width = 190;
  private $fontsize = 11;

  public function __construct($actkeyguid)
  {
    parent::__construct();

    $this->guid = $actkeyguid;

    $select = "SELECT ak.Full, ak.Type, ak.Licenses, ak.UpdateUntil, ak.ValidUntil, sb.Email, sb.FirstName, " .
              "sb.LastName, sb.Company " .
              "FROM ActivationKey ak LEFT OUTER JOIN Account a ON ak.AccountId=a.Id " .
              "LEFT OUTER JOIN Subject s ON ak.AccountId=s.AccountId " .
              "LEFT OUTER JOIN SubjectBilling sb ON (s.Uuid=sb.SubjectUuid AND s.Type=0) " .
              "WHERE Guid=UNHEX('" . $this->guid . "')";
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    sqlFreeResult($result);

    // check for unknown activation key
    if (!empty($row))
    {
      // store activation key information
      $this->full =        $row['Full'];
      $this->type =        $row['Type'];
      $this->licenses =    $row['Licenses'];
      $this->updateuntil = $row['UpdateUntil'];
      $this->validuntil =  $row['ValidUntil'];
      $this->email =       $row['Email'];
      $this->user =        $row['FirstName'] . " " . $row['LastName'];
      $this->company =     $row['Company'];
    }

    // load language dependent texts
    $this->texts = array (
      'Forever' => ''
    );
    frontendLoadHtml($this->texts);
  }

  public function generatePdf()
  {
    // obtain product specific information
    switch ($this->type) {

    case 'H':
      $productName =  "ActivityMon Parental Control";
      $firstChapter = "děkujeme Vám, že jste si vybrali náš produkt " . $productName . " jako Vaše řešení pro sledování " .
                      "činností na domácích počítačích a věříme, že s ním budete spokojeni. Nebude-li Vám " .
                      "dostačovat počet zakoupených licencí, neváhejte nás kontaktovat na e-mailové adrese obchod@activitymon.com";
      $downloadUrl =  "https://go.activitymon.com/?to=download-parental&lang=cs";
      $installUrl =   "https://go.activitymon.com/?to=install-parental&lang=cs";
      break;

    case 'C':
      $productName =  "ActivityMon Workstation";
      $firstChapter = "děkujeme Vám, že jste si vybrali náš produkt " . $productName . " jako řešení pro sledování " .
                      "činností na počítačích Vaší společnosti a věříme, že s ním budete spokojeni. Nebude-li Vám " .
                      "dostačovat počet zakoupených licencí, neváhejte nás kontaktovat na e-mailové adrese obchod@activitymon.com";
      $downloadUrl =  "https://go.activitymon.com/?to=download-commercial&lang=cs";
      $installUrl =   "https://go.activitymon.com/?to=install-commercial&lang=cs";
      break;

    case 'S':
      $productName = "ActivityMon Server";
      $firstChapter = "děkujeme Vám, že jste si vybrali náš produkt " . $productName . " jako řešení pro sledování " .
                      "činností na serverech Vaší společnosti a věříme, že s ním budete spokojeni. Nebude-li Vám " .
                      "dostačovat počet zakoupených licencí, neváhejte nás kontaktovat na e-mailové adrese obchod@activitymon.com";
      $downloadUrl =  "https://go.activitymon.com/?to=download-commercial&lang=cs";
      $installUrl =   "https://go.activitymon.com/?to=install-commercial&lang=cs";
      break;

    case 'T':
      $productName = "ActivityMon Terminal Server";
      $firstChapter = "děkujeme Vám, že jste si vybrali náš produkt " . $productName . " jako řešení pro sledování " .
                      "činností na serverech Vaší společnosti a věříme, že s ním budete spokojeni. Nebude-li Vám " .
                      "dostačovat počet zakoupených licencí, neváhejte nás kontaktovat na e-mailové adrese obchod@activitymon.com";
      $downloadUrl =  "https://go.activitymon.com/?to=download-commercial&lang=cs";
      $installUrl =   "https://go.activitymon.com/?to=install-commercial&lang=cs";
      break;

    }

    $this->SetCreator('www.ActivityMon.com', true);
    $this->SetAuthor('Roman Švihálek, ActivityMon Software', true);
    $this->SetTitle($productName, true);

    $this->SetMargins(10, PDF_MARGIN_TOP, 10);
    $this->SetHeaderMargin(PDF_MARGIN_HEADER);
    $this->SetFooterMargin(PDF_MARGIN_FOOTER);
//    $this->AliasNbPages();
    $this->AddPage('P', 'A4', 0);

    $this->fontNormal();

    $text = "Vážený zákazníku,";
    $this->MultiCell(190, 7, pdf_string($text), 0, 'L', 0);

    $this->MultiCell(190, 5, pdf_string($firstChapter), 0, 'L', 0);
    //$this->Ln();

    $infox = $this->GetX() + 75;
    $infoy = $this->GetY() + 5;
    $this->Image(__DIR__ . '/img/' . $this->type . '.png', null /*$x*/, $infoy, 70);
    //$this->Ln();
    $x = $this->GetX();
    //$y = $this->GetY();

    // activation key
    $this->SetXY($infox, $infoy);
    $this->SetFillColor(217);
    $this->fontBold(12);
    $text = "Aktivační klíč: " . $this->full . "\n";
    $this->MultiCell(115, 8, pdf_string($text), 0, 'L', 1);
    $this->SetX($infox);
    $this->fontNormal(12);
    $text = "Počet licencí: " . $this->licenses . "\n" .
            "Platnost aktualizací: do " . frontendDate($this->updateuntil) . "\n" .
            "Platnost licence: " . (empty($this->validuntil) ? $this->texts['Forever'] : $this->validuntil) . "\n";
    $this->MultiCell(115, 8, pdf_string($text), 0, 'L', 1);
    $this->Ln();

    // license owner
    $this->SetX($infox);
    $this->fontBold(12);
    $text = "Vlastník licence\n";
    $this->MultiCell(115, 8, pdf_string($text), 0, 'L', 1);
    $this->SetX($infox);
    $this->fontNormal(12);
    $text = "E-mail: " . $this->email . "\n" .
            "Uživatel: " . $this->user . "\n" .
            "Společnost: " . $this->company . "\n";
    $this->MultiCell(115, 8, pdf_string($text), 0, 'L', 1);
    //$this->Ln();
    $y = $this->GetY() + 10;

    $this->fontNormal();
    $this->SetXY($x, $y);
    //$this->SetX($x);
    $text = "Produkt aktivujete následujícím postupem:";
    $this->MultiCell(190, 6, pdf_string($text), 0, 'L', 0);

    $text = "- spusťte Prohlížeč aktivit, naleznete jej ve Start menu, ve složce ActivityMon. V případě neviditelné instalace použijte kombinaci kláves zadanou při instalaci. Pokud jste nechali implicitní nastavení spustíte Prohlížeč aktivit tak, že při stisknutých klávesách Ctrl+Alt napíšete ACTIVITYMON\n" .
            "- vložte přístupové heslo k uloženým aktivitám (zadané v rámci instalace programu), nebo klepněte na tlačítko Storno\n" .
            "- v Prohlížeči aktivit se přepněte na záložku ActivityMon\n" .
            "- klepněte na tlačítko Aktivovat...\n" .
            "- vložte Váš aktivační klíč, abyste předešli problémům se špatným zadáním klíče doporučujeme použít funkce Kopírovat/Vložit\n" .
            "- klepněte na tlačítko Aktivovat";
    $this->MultiCell(190, 5, pdf_string($text), 0, 'L', 0);
    //$this->Ln();
    $this->SetY($this->GetY() + 5);

    $this->urlMultiCell("Aktuální verze produktu " . $productName . " je dostupná na stránkách www.ActivityMon.com:",
                        $downloadUrl);

    $this->urlMultiCell("Podrobný návod jak program nainstalovat naleznete zde:",
                        $installUrl);
    
    $this->urlMultiCell("Podrobný návod jak program aktivovat naleznete zde:",
                        "https://go.activitymon.com/?to=activation&lang=cs");
    
    $this->urlMultiCell("Zajistěte si odběr informací o novinkách produktů ActivityMon a využijte naplno možnosti, které Vám dávají aktualizace produktu, jenž jsou součástí zakoupené licence:",
                        "https://go.activitymon.com/?to=news&lang=cs");
    
    $this->urlMultiCell("V případě jakýchkoli dotazů, námětů nebo problémů, nás kontaktujte na e-mailové adrese podpora@activitymon.com nebo použijte formulář",
                        "https://go.activitymon.com/?to=contact&lang=cs");
    $this->Ln();

    $text = "S pozdravem tým ActivityMon Software";
    $this->MultiCell(190, 6, pdf_string($text), 0, 'L', 0);

    return $this->Output('actkey.pdf', 'S');
  }

  private function fontNormal($size=NULL)
  {
    if (empty($size))
    {
        $size = $this->fontsize;
    }

    $this->SetTextColor(0, 0, 0);
    $this->SetFont(FONT_NAME, '', $size);
  }

  private function fontBold($size=NULL)
  {
    if (empty($size))
    {
        $size = $this->fontsize;
    }

    $this->SetTextColor(0, 0, 0);
    $this->SetFont(FONT_NAME, 'B', $size);
  }

  private function fontUrl()
  {
    $this->SetTextColor(0, 0, 255);
    $this->SetFont(FONT_NAME, 'U', $this->fontsize);
  }

  private function urlMultiCell($text, $url)
  {
    $this->fontNormal();
    $this->MultiCell($this->width, 5, pdf_string($text), 0, 'L', 0);

    $this->fontUrl();
    $this->MultiCell($this->width, 5, pdf_string($url), 0, 'L', 0);

    $this->SetY($this->GetY() + 2);
    $this->fontNormal();
  }

  function header()
  {
    $this->Image(__DIR__ . '/img/header.png', null /*$x*/, 15, 190);

    //$this->Ln();
    //$this->Ln();
  }

  function footer()
  {
/*    $this->SetY(-15);
    $this->SetFont('Arial', '', 8);
    $this->Cell(0, 10, pdf_string($this->text['Page']) . ' ' . $this->PageNo() . '/{nb}', 0, 0, 'C');*/
  }
}
?>
