@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Dispatch Quantity'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZDIS_QTY_TMG as select from I_MaterialDocumentItem_2 as A


{ key A.Material,
 key  A.SalesOrder,
      A.SalesOrderItem,
      
      sum(cast(A.QuantityInBaseUnit as abap.dec( 15, 3 ))) as Disp_Qty
    
}


  where
      A.GoodsMovementType = '411' and
      A.GoodsMovementIsCancelled = ''



group by
    A.Material,
    A.SalesOrder,
    A.SalesOrderItem
