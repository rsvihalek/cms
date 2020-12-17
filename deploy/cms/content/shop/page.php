<?php
/*
 *  Shop page base class
 *
 *  (c) Copyright 2019 - 2020, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

include_once(__DIR__ . '/../../page.php');

class PageShopBase extends PageContact
{
  protected $pricelistid = 0;

  public function __construct()
  {
    global $environment;

    parent::__construct();

    // obtain id of the current pricelist
    $currentDateTime = $environment->getCurrentDateTime();
    $select = "SELECT Id FROM Pricelist WHERE ValidFrom<='" . $currentDateTime->format('Y-m-d H:i:s') . "' " .
              "ORDER BY ValidFrom DESC LIMIT 1";
    $this->pricelistid = sqlSelectId($select);

    $this->texts['ShareIt'] = '';
    $this->texts['ActivationKey'] = '';
    $this->texts['Subscription1'] = '';
    $this->texts['Subscription3'] = '';
    $this->texts['Subscription6'] = '';
    $this->texts['Subscription12'] = '';
    $this->texts['Validity'] = '';
    $this->texts['Updates'] = '';
    $this->texts['Months'] = '';
  }

  protected function generateIndex(): string
  {
    $args = [];
    return $this->renderTemplate('shop/index.html.twig', $args);
  }

  protected function licenseType($subscription, $months): string
  {
    if ($subscription)
    {
      switch ($months) {
      case 12: return $this->texts['Subscription12'];
      case 6:  return $this->texts['Subscription6'];
      case 3:  return $this->texts['Subscription3'];
      case 1:  return $this->texts['Subscription1'];
      }
  
      // TODO: terminate processing
      return '';
    }
  
    return $this->texts['ActivationKey'];
  }
  
  protected function productLabel($name, $subscription, $months): string
  {
    return $name . ', ' . $this->licenseType($subscription, $months);
  }
}
?>