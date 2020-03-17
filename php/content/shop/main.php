<?php
include_once(__DIR__ . '/page.php');
include_once(__DIR__ . '/../../invoice.php');
include_once(__DIR__ . '/../../confirmation.php');

class PageShop extends PageShopBase
{
  private $show = '';
  private $invoiceguid = '';
  private $errormsg = '';

  public function __construct()
  {
    parent::__construct();

    $this->texts['AgreeTerms'] = '';
    $this->texts['ApplyCoupon'] = '';
//    'Invoice'         => '',
    $this->texts['InvoiceProforma'] = '';
    $this->texts['Provider'] = '';
    $this->texts['Customer'] = '';
    $this->texts['PaymentTransfer'] = '';
    $this->texts['BankAccountCZ'] = '';
    $this->texts['BankAccountSK'] = '';
    $this->texts['VariableSymbol'] = '';
    $this->texts['IssueDate'] = '';
//    'VatDate'         => '',
    $this->texts['ExpireDate'] = '';

    $this->links['ShopCart'] = '';
    $this->links['DownloadInvoice'] = '';
    $this->links['TermsConditions'] = '';
  }

  protected function title(): string
  {
    return $this->texts['Shop'];
  }

  private function addProductToCart(string $productUuid, int $quantity): void
  {
    global $environment;
    global $session;

    // insert record into the cart
    $guid = $environment->generateUuid();
    $insert = "INSERT INTO CartItem (Guid, UserSessionGuid, ProductShopGuid, Quantity) VALUES (" .
              "UNHEX('" . $guid . "'), " .
              "UNHEX('" . $session['id'] . "'), " .
              "UNHEX('" . $productUuid . "'), " .
              ((string) $quantity) . ")";
    sqlExecute($insert);

    // update cart total
    sessionUpdateCart();

    $this->show = 'cart';
  }

  protected function generateBody(): string
  {
    $categories = [
      $this->productCategory(1),
      $this->productCategory(2),
  //    $this->productCategory(3)
    ];

    $args = [
      'categories' => $categories
    ];

    return $this->renderTemplate('shop/main.html.twig', $args);
  }

  private function generatePrice($price, $langid): string
  {
    $pricevat = round($price * (1 + VAT), 2, PHP_ROUND_HALF_UP);
    return frontendMoney($pricevat, $langid) . " " . $this->texts['WithVat'] . "<br />" .
           frontendMoney($price, $langid) . " " . $this->texts['WithoutVat'];
  }
  
  private function productCategory(int $categoryid)
  {
    global $session;

    $categoryrows = [];
    
    // show available products
    $select = "SELECT HEX(Guid) AS Guid, p.Name AS Name, ps.Subscription, ps.Months, p.ProductUnitId, p.BoxUrl AS BoxUrl " .
              "FROM ProductShop ps LEFT OUTER JOIN Product p ON ps.ProductId=p.Id " .
//              "LEFT OUTER JOIN SetupProduct sp ON p.SetupProductId=sp.Id " .
              "WHERE ps.Enabled=1 AND p.ProductCategoryId=" . $categoryid . " " .
              "ORDER BY Subscription DESC, Months DESC, ProductId ASC";
    $result = sqlSelect($select);

    $row = sqlFetchRow($result);
    if (!empty($row))
    {
      $categoryrow = [];
      do {

        // obtain product data
        $guid = $row['Guid'];
        $name = $row['Name'];
        $subscription = $row['Subscription'];
        $months = $row['Months'];
        $unitid = $row['ProductUnitId'];
        $boxurl = $row['BoxUrl'];

        // obtain name of the product
        $label = $this->productLabel($name, $subscription, $months);

        // obtain product updates
        $params['%MONTHS%'] = $months;
        $months = $this->texts['Months'];
        actmonReplace($months, $params);
        $params['%UPDATES%'] = $months;

        // obtain product validity
        if ($subscription)
        {
          $params['%VALIDITY%'] = $params['%UPDATES%'];
        }
        else
        {
          $params['%VALIDITY%'] = $this->texts['NeverExpires'];
        }

        $validity = $this->texts['Validity'];
        actmonReplace($validity, $params);

        $updates = $this->texts['Updates'];
        actmonReplace($updates, $params);

        // generate product prices table
        $select = "SELECT Price, MinLicenses, MaxLicenses FROM ProductPrice " .
                  "WHERE PricelistId=" . $this->pricelistid . " AND ProductShopGuid=UNHEX('" . $guid . "') " .
                  "ORDER BY MinLicenses ASC";
        $priceresult = sqlSelect($select);

        $pricelist = [];
        $min = null;
        $max = null;

        $pricerow = sqlFetchRow($priceresult);
        while (!empty($pricerow))
        {
          // obtain price details
          $price =       $pricerow['Price'];
          $minlicenses = $pricerow['MinLicenses'];
          $maxlicenses = $pricerow['MaxLicenses'];

          if (empty($min) || ($min > $minlicenses))
          {
            $min = $minlicenses;
          }
          if (empty($max) || ($max < $maxlicenses))
          {
            $max = $maxlicenses;
          }

          $pricelistrow = [
            'min' => $minlicenses,
            'max' => $maxlicenses,
            'units' => $this->texts[frontendUnits($maxlicenses, $unitid)],
            'amount' => $this->generatePrice($price, $session['langid'])
          ];
          array_push($pricelist, $pricelistrow);

          $pricerow = sqlFetchRow($priceresult);
        }

        // just 3 products on the line
        if (count($categoryrow) >= 3)
        {
          array_push($categoryrows, $categoryrow);
          $categoryrow = [];
        }

        $product = [
          'label' =>     $label,
          'boxurl' =>    $boxurl,
          'guid' =>      $guid,
          'min' =>       $min,
          'max' =>       $max,
          'validity' =>  $validity,
          'updates' =>   $updates,
          'pricelist' => $pricelist
        ];
        array_push($categoryrow, $product);

        $row = sqlFetchRow($result);
      } while (!empty($row));

      array_push($categoryrows, $categoryrow);
    }
    sqlFreeResult($result);

    $category = [
      'rows' => $categoryrows
    ];
    return $category;
  }
}
$page = new PageShop();
?>