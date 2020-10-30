<?php
include_once(__DIR__ . '/FormIncomeReport.php');
include_once(__DIR__ . '/FormSocialReport.php');
include_once(__DIR__ . '/FormHealthReport.php');

class FormAnnualReport extends Form
{
  public function __construct($accountId)
  {
    $this->title = "Roční přehled";
    parent::__construct(7, $accountId);

    $this->rows = [
      [
        'name' =>  '1.',
        'label' => 'Daně a pojištění',
        'type' =>  'label'
      ],
      [
        'name' =>  '1.1',
        'label' => 'Zdravotní pojištění',
        'type' =>  'money'
      ],
      [
        'name' =>  '1.2',
        'label' => 'Sociální pojištění',
        'type' =>  'money'
      ],
      [
        'name' =>  '1.3',
        'label' => 'Daň z příjmu',
        'type' =>  'money'
      ],
      [
        'name' =>  '1.4',
        'label' => 'Celkem',
        'type' =>  'money'
      ],
      [
        'name' =>  '1.5',
        'label' => 'Měsíčně',
        'type' =>  'money'
      ],
      [
        'name' =>  '2.',
        'label' => 'Zálohy na příští rok',
        'type' =>  'label'
      ],
      [
        'name' =>  '2.1',
        'label' => 'Záloha na zdravotní pojištění',
        'type' =>  'money'
      ],
      [
        'name' =>  '2.2',
        'label' => 'Záloha na sociální pojištění',
        'type' =>  'money'
      ],
      [
        'name' =>  '2.3',
        'label' => 'Měsíčně',
        'type' =>  'money'
      ],
      [
        'name' =>  '2.4',
        'label' => 'Záloha na daň z příjmu',
        'type' =>  'money'
      ],
    ];
  }

  public function calculate(): void
  {
    $healthReport = formHealthReport($this->accountId, $this->year);
    $healthInsurance = $healthReport->getInsurance();
    $this->storeResultFloat('1.1', $healthInsurance);

    $socialReport = formSocialReport($this->accountId, $this->year);
    $socialInsurance = $socialReport->getInsurance();
    $this->storeResultFloat('1.2', $socialInsurance);

    $incomeReport = formIncomeReport($this->accountId, $this->year);
    $incomeTax = $incomeReport->getTax();
    $this->storeResultFloat('1.3', $incomeTax);

    $total = $healthInsurance + $socialInsurance + $incomeTax;
    $this->storeResultFloat('1.4', $total);

    $monthly = $total / 12.0;
    $this->storeResultFloat('1.5', $monthly);

    $healthInsurance = $healthReport->getNextDeposit();
    $this->storeResultFloat('2.1', $healthInsurance);

    $socialInsurance = $socialReport->getNextDeposit();
    $this->storeResultFloat('2.2', $socialInsurance);

    $total = $healthInsurance + $socialInsurance;
    $this->storeResultFloat('2.3', $total);

    $incomeTax = $incomeReport->getNextDeposit();
    $this->storeResultFloat('2.4', $incomeTax);
  }
}

function formAnnualReport($accountId, $year)
{
  $form = new FormAnnualReport($accountId);
  $form->initializeYear($year);
  return $form;
}
?>