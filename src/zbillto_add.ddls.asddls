@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZSD_SR_BilltoParty'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
define view entity ZBILLTO_ADD as select from  I_SalesDocumentPartner as a 
                  left outer join I_Address_2  as b on( b.AddressID = a.AddressID )
                  left outer join I_Customer  as c on( c.Customer = a.Customer )
                  left outer join I_RegionText  as d on( d.Region = b.Region and d.Language = 'E' and d.Country = 'IN')

                   
                  
{ key a.SalesDocument,
  key a.Customer,
  key a.AddressID,
      concat(b.OrganizationName1,concat( b.OrganizationName2 ,concat( b.OrganizationName3,b.OrganizationName3  ))) as BillToName,
concat(b.HouseNumber,concat( b.StreetName ,concat( b.StreetPrefixName1,concat(b.StreetPrefixName1 ,concat(b.StreetSuffixName1,concat(b.StreetSuffixName1 ,b.VillageName ))) ))) as billToadd,
      b.Region, 
      b.CityName, 
      b.PostalCode,  
      c.Customer as c_cust,
      c.TaxNumber3,
      d.RegionName 
}where a.PartnerFunction = 'RE'
