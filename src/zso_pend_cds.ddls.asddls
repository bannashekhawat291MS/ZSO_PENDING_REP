@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SO Pending Report CDS'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZSO_PEND_CDS
  as select distinct from    I_SalesDocument               as a
    left outer join I_SalesDocumentItem           as b    on(
         b.SalesDocument = a.SalesDocument
       )
    left outer join I_SalesDocument               as Inq  on(
       Inq.SalesDocument = a.ReferenceSDDocument
     )
//    left outer join I_DeliveryDocumentItem        as DELI on( // One SO One Delivery KULDEEP JI
//      DELI.ReferenceSDDocument         = b.SalesDocument
//      and DELI.ReferenceSDDocumentItem = b.SalesDocumentItem
//    )
//    left outer join I_DeliveryDocument            as DELH on(
//      DELH.DeliveryDocument = DELI.DeliveryDocument
//    )
    
    
    
    left outer join I_Customer                    as c    on(
         c.Customer = a.SoldToParty
       )
    left outer join I_DistributionChannelText     as e    on(
         e.DistributionChannel = a.DistributionChannel
         and e.Language        = 'E'
       )
    left outer join I_DivisionText                as f    on(
         f.Division     = a.OrganizationDivision
         and e.Language = 'E'
       )
    left outer join ZBILLING_AMOUNT               as I    on(
         I.SalesDocument         = b.SalesDocument
         and I.SalesDocumentItem = b.SalesDocumentItem
       )
    left outer join I_SalesDocItemPricingElement  as j    on(
         j.SalesDocument         = b.SalesDocument
         and j.SalesDocumentItem = b.SalesDocumentItem
         and j.ConditionType       = 'ZR00'
         and j.ConditionInactiveReason <> 'X'
       )
    left outer join YDELIVERY_QUANTITY            as g    on(
         g.SalesDocument         = b.SalesDocument
         and g.SalesDocumentItem = b.SalesDocumentItem
       )
    left outer join ZCURR_STOCK                   as st   on(
        st.Product   = b.Product
        and st.Plant = b.Plant
      )

    left outer join I_Product                     as p    on(
         p.Product = b.Product
       )

    left outer join I_ExtProdGrpText              as ext  on(
       ext.ExternalProductGroup = p.ExternalProductGroup
       and ext.Language         = 'E'
     )
    left outer join I_SalesDocumentRjcnReasonText as sor  on(
       sor.SalesDocumentRjcnReason = b.SalesDocumentRjcnReason
       and sor.Language            = 'E'
     )
    left outer join ZBOM_ACTIVITY_CDS             as BOM  on(
       BOM.Product   = b.Product
       and BOM.Plant = b.Plant
     )
      left outer join ZPLANORDER               as ZPL    on(
         ZPL.SalesOrder         = b.SalesDocument
         and ZPL.SalesOrderItem = b.SalesDocumentItem
         and ZPL.Product = b.Product
       )
       left outer join I_SalesDocumentTypeText as sot on ( sot.SalesDocumentType = a.SalesDocumentType and sot.Language = 'E' )



       left outer join ZPLANORDER_STATUS as plna_status on (plna_status.SalesDocument = b.SalesDocument and
                                                            plna_status.SalesDocumentItem = b.SalesDocumentItem and
                                                            plna_status.Product = b.Product)


       left outer join ZBILLTO_ADD as BILLTO on (BILLTO.SalesDocument = a.SalesDocument and
                                                 BILLTO.Customer      = a.SoldToParty)

      left outer join ZSHIPTO_ADD  as SHIPTO on (SHIPTO.SalesDocument = a.SalesDocument )
//                                                 SHIPTO.Customer      = a.SoldToParty)

 left outer join ZSHIP_ADD_TAB_CDS as TMG on (TMG.CustomrCode = a.SoldToParty and 
                                              TMG.ShippingCode = a.YY1_ShippingAddress_SDH )
                                              
                                              
///////////////////////////////ADDED BY VINOD SINGH CHOUHAN 09.01.2026


//  Left outer Join zsd_cust_tmg_tab AS VN ON right(a.SoldToParty, 8) = VN.customer

left outer join zsd_cust_tmg_tab as vn on a.SoldToParty = lpad( vn.customer, 10, '0' )

left outer join ZDIS_QTY_TMG as TMGQ on (TMGQ.SalesOrder      = a.SalesDocument and
                                         TMGQ.SalesOrderItem  = b.SalesDocumentItem and
                                         TMGQ.Material = b.Product)


                                              

{

  key    Inq.ReferenceSDDocument                                     as Inquiry,
  key    a.ReferenceSDDocument                                       as Quotations,
  key    a.SalesDocument,
  key    b.SalesDocumentItem                                         as Item,
         a.SoldToParty,
         a.SalesDocumentType,
         sot.SalesDocumentTypeName ,
         a.RequestedDeliveryDate,
//         DELH.ActualGoodsMovementDate,
         c.CustomerName,
         a.SalesDocumentDate,
         a.PurchaseOrderByCustomer,
         a.CustomerPurchaseOrderDate,
         a.DistributionChannel,
         b.OrganizationDivision,
         a.TransactionCurrency,
         b.SalesDocumentItemText,
         b.Plant,
         a.CreationDate,
         a.CustomerPaymentTerms,
         b.MaterialByCustomer,
         e.DistributionChannelName,
         f.DivisionName,
         b.TransactionCurrency as Currency ,
         b.PriceDetnExchangeRate ,
         cast(b.NetPriceAmount as abap.dec( 23, 3 ) )                as NetPriceAmount,
         cast(b.OrderQuantity as abap.dec( 23, 3 ) )                 as OrderQuantity,
         b.OrderQuantityUnit  
          as OrderQuantityUnit,
          
          

//         cast(g.Delivery_Quantity as abap.dec( 23, 3 ))              as Delivery_Quantity,   // COMMENTED BY VINOD SINGH
         
         
         
         
         g.DeliveryQuantityUnit                                      as DeliveryQuantityUnit,
         
//         cast( case when g.Delivery_Quantity is not initial
//         then b.OrderQuantity - g.Delivery_Quantity
//         else b.OrderQuantity end as abap.dec( 23, 3 ))              as Pending_Order_Qty,

     case when vn.customer is not initial and TMGQ.Disp_Qty is not initial
              then cast( cast(b.OrderQuantity as abap.dec( 23, 3 )) - cast(TMGQ.Disp_Qty as abap.dec( 23, 3 )) as abap.dec( 23, 3 ))
              when g.Delivery_Quantity is not initial
              then cast( cast(b.OrderQuantity as abap.dec( 23, 3 )) - cast(g.Delivery_Quantity as abap.dec( 23, 3 )) as abap.dec( 23, 3 ))
              else cast(b.OrderQuantity as abap.dec( 23, 3 ))
              end as Pending_Order_Qty,
         
         cast( j.ConditionAmount as abap.dec( 23, 3 ) )              as ConditionAmount,
         
         cast( I.DespatchValue as abap.dec( 23, 3 ))                 as DespatchValue,
         
         case when I.DespatchValue is not initial
             then cast( j.ConditionAmount as abap.dec( 13, 2 ) ) - I.DespatchValue
             else cast( j.ConditionAmount as abap.dec( 13, 2 ) ) end as BalanceValue,
             
         b.Product,
         st.MaterialBaseUnit,
         @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
         st.STOCK_QTY,

         b.SDProcessStatus,
         a.LastChangeDate,
//         BOM.Currency,
         @Semantics.amount.currencyCode: 'Currency'
         BOM.StandardPrice,
         BOM.BOMAvl,
         BOM.ProductionVersion,
         BOM.ROUTING,

         p.ExternalProductGroup,
         ext.ExternalProductGroupName,
         case when b.SalesDocumentRjcnReason is initial
           then 'NO'
           else  b.SalesDocumentRjcnReason end                       as SalesDocumentRjcnReason,
         sor.SalesDocumentRjcnReasonName,
         
         ZPL.PlannedOrder ,
         case when ZPL.PlannedOrder is not initial 
         then 'YES'
         else 'NO' end as MRPRunStatus,
         
         plna_status.Planeorderstatus,
         
         BILLTO.billToadd     as billToadd_BILLTO,
         BILLTO.BillToName    as BillToName_BILLTO,
         BILLTO.CityName      as CityName_BILLTO,
         BILLTO.PostalCode    as PostalCode_BILLTO,
         BILLTO.Region        as Region_BILLTO,
         BILLTO.RegionName    as RegionName_BILLTO,
         
         
         
         
//        SHIPTO.billToadd     as billToadd_SHIPTO,
          case when a.YY1_ShippingAddress_SDH is not initial
               then TMG.ShiptoPartyAddress
               else SHIPTO.billToadd
               end as billToadd_SHIPTO,
         
         
//        SHIPTO.BillToName    as BillToName_SHIPTO,
          case when a.YY1_ShippingAddress_SDH is not initial
               then TMG.CustomrName
               else SHIPTO.BillToName
               end as BillToName_SHIPTO,
           
//        SHIPTO.CityName      as CityName_SHIPTO,
          case when a.YY1_ShippingAddress_SDH is not initial
               then TMG.CityName
               else SHIPTO.CityName
               end as CityName_SHIPTO,
          
          
//        SHIPTO.PostalCode    as PostalCode_SHIPTO,
          case when a.YY1_ShippingAddress_SDH is not initial
               then TMG.postalCode
               else SHIPTO.PostalCode
               end as PostalCode_SHIPTO,
          
          
//        SHIPTO.Region        as Region_SHIPTO,
          case when a.YY1_ShippingAddress_SDH is not initial
               then TMG.RegionCode
               else SHIPTO.Region
               end as Region_SHIPTO,
          
          
//        SHIPTO.RegionName    as RegionName_SHIPTO
          case when a.YY1_ShippingAddress_SDH is not initial
               then TMG.RegionName
               else SHIPTO.RegionName
               end as RegionName_SHIPTO,
               
               
               vn.customer,

               
               case when vn.customer is not initial 
                    then TMGQ.Disp_Qty
                    else cast(g.Delivery_Quantity as abap.dec( 23, 3 )) 
                    end as Delivery_Quantity
                    
    
         
         
         
         
         
//         SCH.ScheduleLineCategory,
//         SCH.SalesDocumentItem




}
where
  
         a.SalesDocumentType         =  'TA'
      or a.SalesDocumentType         =  'CBFD' 
  and a.CompleteDeliveryIsDefined != 'X'
  and b.PartialDeliveryIsAllowed  <> 'A'
 
//and g.PENDQTY <> 0
