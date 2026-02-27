@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PLAN ORDER STATUS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZPLANORDER_STATUS as select from I_SalesDocumentItem as a

left outer join I_PlannedOrder as b on (b.SalesOrder = a.SalesDocument and
                                        b.SalesOrderItem = a.SalesDocumentItem and
                                        b.Product = a.Product)
                                        
                                        
{   key a.SalesDocument,
    key a.SalesDocumentItem,
    key a.Product,
        case when b.PlannedOrder is not initial
             then 'YES'
             else 'NO' end as Planeorderstatus
             
}
