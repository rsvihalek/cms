<?php
/*
 *  ShareIt purchase script
 *
 *  (c) Copyright 2018 - 2021, ActivityMon Software
 *      All Rights Reserved
 *
 *  author: Roman Svihalek
 */

// testing card number:
// test542679453766

include_once(__DIR__ . '/../script.php');
include_once(__DIR__ . '/../notification.php');

// TODO: use transaction!!!

class ShareItScript extends Script
{
  public function invoke()
  {
    global $environment;

    // load purchase data from the POST
    $PURCHASE_ID =           $environment->getParam('PURCHASE_ID');
    $RUNNING_NO =            $environment->getParam('RUNNING_NO');
    $PURCHASE_DATE =         $environment->getParam('PURCHASE_DATE');
    $PRODUCT_NAME =          $environment->getParam('PRODUCT_NAME');
    $PRODUCT_ID =            $environment->getParam('PRODUCT_ID');
    $QUANTITY =              $environment->getParam('QUANTITY');
    $REG_NAME =              $environment->getParam('REG_NAME');
    $ADDITIONAL1 =           $environment->getParam('ADDITIONAL1');
    $ADDITIONAL2 =           $environment->getParam('ADDITIONAL2');
    $RESELLER =              $environment->getParam('RESELLER');
    $LASTNAME =              $environment->getParam('LASTNAME');
    $FIRSTNAME =             $environment->getParam('FIRSTNAME');
    $COMPANY =               $environment->getParam('COMPANY');
    $EMAIL =                 $environment->getParam('EMAIL');
    $PHONE =                 $environment->getParam('PHONE');
    $FAX =                   $environment->getParam('FAX');
    $STREET =                $environment->getParam('STREET');
    $CITY =                  $environment->getParam('CITY');
    $ZIP =                   $environment->getParam('ZIP');
    $STATE =                 $environment->getParam('STATE');
    $COUNTRY =               $environment->getParam('COUNTRY');
    $ENCODING =              $environment->getParam('ENCODING');
    $LANGUAGE_ID =           $environment->getParam('LANGUAGE_ID');
    $PROMOTION_NAME =        $environment->getParam('PROMOTION_NAME');
    $PROMOTION_COUPON_CODE = $environment->getParam('PROMOTION_COUPON_CODE');
    $IS_TEST =               $environment->getParam('IS_TEST');
    $NLALLOW =               $environment->getParam('NLALLOW');

    $test = empty($IS_TEST) ? 0 : 1;

    //scriptStart();
    $authuser = $environment->getAuthUser();
    logDebug('Authenticated user: ' . $authuser);

    // TODO: check IP of the request sender, it has to be 217.65.128.x for ShareIt.de requests

    // only secured connection are allowed
    if (!$environment->isHttps())
    {
      logWarning('Only secured connections are allowed');
      $environment->exitScript(401);
    }

    // for testing purposes accept connections just from the backend
    if (($authuser != 'keygen') && !actmonIsBackEndAddr())
    {
      logWarning('User ' . $authuser . ' is allowed to connect just from the backend');
      $environment->exitScript(401);
    }

    // validate obtained data
    if (empty($PRODUCT_ID))
    {
      logError('No product specified, PRODUCT_ID is empty');
      $environment->exitScript(400);
    }
    if (strlen($PURCHASE_DATE) != 10)
    {
      logError('Invalid purchase date length (10 characters expected): ' . $PURCHASE_DATE);
      $environment->exitScript(400);
    }
    $date = substr($PURCHASE_DATE, 6, 4) . '/' . substr($PURCHASE_DATE, 3, 2) . '/' . substr($PURCHASE_DATE, 0, 2);
    // TODO: perform more validations

    // set response type to ensure the activation key is included in the e-mail
    header("Content-type: text/plain");

    // check existing ShareIt purchases for the sent one
    $select = 'SELECT HEX(PurchaseGuid) AS PurchaseGuid, IS_TEST, PURCHASE_DATE, PRODUCT_NAME, PRODUCT_ID, QUANTITY, REG_NAME, ' .
              'EMAIL FROM PurchaseShareIt WHERE PURCHASE_ID=' . $PURCHASE_ID;
    $result = sqlSelect($select);
    $row = sqlFetchRow($result);
    if (!empty($row))
    {
      $purchaseguid = $row['PurchaseGuid'];

      // validate rest of the ShareIt purchase
      // TODO: implement this
    }
    sqlFreeResult($result);

    if (empty($purchaseguid))
    {
      logInformation('ShareIt ' . $PURCHASE_ID . ' PURCHASE_ID has not been found in the database, it will be handled as the new one');

      // find the ShareIt product definition
      $select = 'SELECT Name, Enabled, Type, MinQuantity, MaxQuantity, Licenses FROM ProductShareIt WHERE ProductId=' . $PRODUCT_ID;
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (empty($row))
      {
        logError('Unknown product, PRODUCT_ID has not been found in ProductShareIt table: ' . $PRODUCT_ID);
        $environment->exitScript(400);
      }

      // obtain activation key specification
      $name =        $row['Name'];
      $enabled =     $row['Enabled'];
      $type =        $row['Type'];
      $minquantity = $row['MinQuantity'];
      $maxquantity = $row['MaxQuantity'];
      $licenses =    $row['Licenses'];
      logDebug('Product ' . $PRODUCT_ID . ' found: ' . $name . ', ' . ($enabled ? 'enabled' : 'disabled') . ', type ' . $type . ', min quantity ' . $minquantity . ', max quantity ' . $maxquantity . ', licenses ' . (empty($licenses) ? '<null>' : $licenses));
      sqlFreeResult($result);

      // stop processing of disabled products
      if (!$enabled)
      {
        logWarning($PRODUCT_ID . ' ShareIt product is disabled, request processing stoped');
        $environment->exitScript(400);
      }

      // validate quantity
      if (($QUANTITY < $minquantity) || ($QUANTITY > $maxquantity))
      {
        logError('Invalid quantity for ' . $PRODUCT_ID . ' product, QUANTITY is not within the defined range: ' . $QUANTITY . ' (' . $minquantity . ' - ' . $maxquantity . ')');
        $environment->exitScript(400);
      }

      // find activation key for the ShareIt product
      if (empty($licenses))
      {
        $licenses = $QUANTITY;
      }
      // hash is handled as VARCHAR because of PHP integer limits
      $select = "SELECT Id, Full, Type, CustomerNo, CAST(Hash AS VARCHAR(50)) AS Hash, ValidUntil, UpdateUntil " .
                "FROM ShopActivationKey " .
                "WHERE Type='" . $type . "' AND Licenses=" . $licenses . " " .
                "ORDER BY CustomerNo ASC " .
                "LIMIT 1";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      sqlFreeResult($result);
      if (empty($row))
      {
        logError('No activation key is available for purchase for product '. $name . ' (' . $PRODUCT_ID . ')');
        $environment->exitScript(400);
      }

      // obtain activation key
      $keyid =       $row['Id'];
      $key =         $row['Full'];
      $type =        $row['Type'];
      $customerno =  $row['CustomerNo'];
      $hash =        $row['Hash'];
      $validuntil =  $row['ValidUntil'];
      $updateuntil = $row['UpdateUntil'];
      logDebug("Suitable activation key for $name ($PRODUCT_ID) product found: $keyid, $key, $customerno, $hash");

      // try to find existing account with the same e-mail address
      $select = sprintf("SELECT Id FROM Account " .
                        "WHERE Email='%s'",
                        sqlEscapeString(strtolower($EMAIL)));
      $result = sqlSelect($select);
      $row = sqlFetchRow($result);
      sqlFreeResult($result);
      $accountid = empty($row) ? null : $row['Id'];

      // create purchase record
      $purchaseguid = actmonPurchase('ShareIt.de', $test, $accountid);

      // store ShareIt purchase information
      $insert = "INSERT INTO PurchaseShareIt (PurchaseGuid, PURCHASE_ID, " .
        "PURCHASE_DATE, PRODUCT_NAME, PRODUCT_ID, " .
        "QUANTITY, REG_NAME, ADDITIONAL1, ADDITIONAL2, RESELLER, LASTNAME, FIRSTNAME, COMPANY, EMAIL, PHONE, FAX, STREET, CITY, " .
        "ZIP, STATE, COUNTRY, ENCODING, LANGUAGE_ID, IS_TEST, PROMOTION_NAME, PROMOTION_COUPON_CODE, NLALLOW) VALUES (" .
        "UNHEX('" . $purchaseguid . "'), " .
        $PURCHASE_ID . ", " .
        "'" . $date . "', " .
        "'" . $PRODUCT_NAME . "', " .
        $PRODUCT_ID . ", " .
        $QUANTITY . ", " .
        "'" . $REG_NAME . "', " .
        sqlNullString($ADDITIONAL1) . ", " .
        sqlNullString($ADDITIONAL2) . ", " .
        sqlNullString($RESELLER) . ", " .
        "'" . $LASTNAME . "', " .
        "'" . $FIRSTNAME . "', " .
        sqlNullString($COMPANY) . ", " .
        "'" . $EMAIL . "', " .
        sqlNullString($PHONE) . ", " .
        sqlNullString($FAX) . ", " .
        "'" . $STREET . "', " .
        "'" . $CITY . "', " .
        "'" . $ZIP . "', " .
        sqlNullString($STATE) . ", " .
        "'" . $COUNTRY . "', " .
        sqlNullString($ENCODING) . ", " .
        $LANGUAGE_ID . ", " .
        sqlNullString($IS_TEST) . ", " .
        sqlNullString($PROMOTION_NAME) . ", " .
        sqlNullString($PROMOTION_COUPON_CODE) . ", " .
        "'" . $NLALLOW . "')";
      sqlExecute($insert);

      // store purchased activation key
      $actkeyguid = $environment->generateUuid();
      $insert = sprintf("INSERT INTO ActivationKey (Guid, Full, Type, CustomerNo, Licenses, Hash, ValidUntil, " .
                        "UpdateUntil, PurchaseGuid, AccountId) " .
                        "VALUES(0x%s, '%s', '%s', %d, %d, %s, %s, %s, 0x%s, %s)",
                        $actkeyguid,
                        $key,
                        $type,
                        $customerno,
                        $licenses,
                        $hash,
                        sqlNullString($validuntil),
                        sqlNullString($updateuntil),
                        $purchaseguid,
                        empty($accountid) ? 'NULL' : strval($accountid));
      sqlExecute($insert);

      // delete activation key from the shop
      $delete = "DELETE FROM ShopActivationKey WHERE Id=" . $keyid;
      sqlExecute($delete);

      // generate backend request to generate the new activation key for the shop
      // TODO: implement this
    }
    else
    {
      logInformation('ShareIt ' . $PURCHASE_ID . ' purchase has been already handled as ' . $purchaseguid . ' purchase, going to resend existing activation key');

      // find the existing activation key of the purchase
      $select = "SELECT Full FROM ActivationKey WHERE PurchaseGuid=UNHEX('" . $purchaseguid . "')";
      $result = sqlSelect($select);

      $row = sqlFetchRow($result);
      if (empty($row))
      {
        logCritical('No activation key found for ' . $purchaseguid . ' purchase, ' . $PURCHASE_ID . 'ShareIt\'s PURCHASE_ID');
        $environment->exitScript(500);
      }

      $key = $row['Full'];

      sqlFreeResult($result);
    }

    $this->appendToOutput($key);
    logInformation('ShareIt request successfully handled: ' . $key);

    //scriptStop();

    // send debuging e-mail
    // TODO: add remote address
    // create notification e-mail content
    global $html;
    notificationHtmlStart();

    notificationHtmlTableStart();
    notificationHtmlTableRow('ShareIt Purchase Id', $PURCHASE_ID);
    notificationHtmlTableRow('Request Retry', $RUNNING_NO);
    notificationHtmlTableRow('Purchase Date', $PURCHASE_DATE);
    notificationHtmlTableRow('Product Name', $PRODUCT_NAME);
    notificationHtmlTableRow('Product It', $PRODUCT_ID);
    notificationHtmlTableRow('Quantity', $QUANTITY);
    notificationHtmlTableRow('Reseller', $RESELLER);
    notificationHtmlTableRow('Registration Name', $REG_NAME);
    notificationHtmlTableRow('First Name', $FIRSTNAME);
    notificationHtmlTableRow('Last Name', $LASTNAME);
    notificationHtmlTableRow('Company', $COMPANY);
    notificationHtmlTableRow('E-mail', $EMAIL);
    notificationHtmlTableRow('Phone', $PHONE);
    notificationHtmlTableRow('Fax', $FAX);
    notificationHtmlTableRow('Street', $STREET);
    notificationHtmlTableRow('City', $CITY);
    notificationHtmlTableRow('Zip', $ZIP);
    notificationHtmlTableRow('State', $STATE);
    notificationHtmlTableRow('Country', $COUNTRY);
    notificationHtmlTableRow('Additional Information 1', $ADDITIONAL1);
    notificationHtmlTableRow('Additional Information 2', $ADDITIONAL2);
    notificationHtmlTableRow('Promotion Name', $PROMOTION_NAME);
    notificationHtmlTableRow('Promotion Coupon Code', $PROMOTION_COUPON_CODE);
    notificationHtmlTableRow('Testing Purchase', $IS_TEST);
    notificationHtmlTableRow('Remote IP address', $environment->getRemoteAddr());
    //notificationHtmlTableRow('POST data', htmlentities($environment->getPostData()));
    notificationHtmlTableRow('Internal Request Id', $environment->getRequestId());
    notificationHtmlTableEnd();

    $html .= "Generated activation key: " . $key . "<br />\n";

    notificationHtmlEnd();

    notificationMail('ShareIt notification', $html);
  }
}

function scriptCreate()
{
  return new ShareItScript();
}
?>
