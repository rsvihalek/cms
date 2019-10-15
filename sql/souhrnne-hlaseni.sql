SELECT (YEAR(i.VatDate) * 12 + MONTH(i.VatDate)) AS Month, i.VatId, SUM(ii.Price) AS Price
FROM InvoiceItem ii LEFT OUTER JOIN Invoice i ON ii.InvoiceGuid=i.Guid
WHERE i.Type=2 AND ii.Vat=0
GROUP BY (YEAR(i.VatDate) * 12 + MONTH(i.VatDate)), i.VatId
ORDER BY Month DESC