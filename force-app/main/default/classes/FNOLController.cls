/**
 * @description       : this class is controller class to create the Claim and related records
 * @author            : Debmallya Pathak
 * @group             : 
 * @last modified on  : 18-08-2025
 * @last modified by  : Debmallya Pathak
**/
public with sharing class FNOLController {
    public static String isVehicleDrivable;
    public static  String severityOfDamage;

    /**
     * @description       : This is a class to represent ClaimDocument
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 18-08-2025
     * @last modified by  : Debmallya Pathak
    **/    
    public class ClaimDocument{
        @InvocableVariable(label='File Name')
        public String fileName;
        @InvocableVariable(label='Content Version Id')
        public String contentVersionId;
    }
    
    /**
     * @description       : This is a class to represent Claim 
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 18-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class ClaimWrapper {
        @InvocableVariable(label='Account Id')
        public String accountId;
        @InvocableVariable(label='Policy Id')
        public String insurancePolicyId;
        @InvocableVariable(label='Policy Asset Id' description='recordId of InsurancePolicyAsset record selected by the user')
        public String insurancePolicyAssetId;
        @InvocableVariable(label='Incident Description')
        public String incidentDescription;
        @InvocableVariable(label='Incident Description Category')
        public String incidentCategory;
        @InvocableVariable(label='Incident Date')
        public Date incidentDate;
        @InvocableVariable(label='Incident Time')
        public Time incidentTime;
        @InvocableVariable(label='Incident Source Fire')
        public String incidentSourceFire;
        @InvocableVariable(label='Incident Location')   
        public String incidentLocation;

        @InvocableVariable(label='Driver Account Id')
        public String driverAccountId;
        @InvocableVariable(label='isOtherDriver')
        public Boolean isOtherDriver;
        @InvocableVariable(label='Other Driver First Name')
        public String otherDriverFirstName;
        @InvocableVariable(label='Other Driver Last Name')
        public String otherDriverLastName;
        @InvocableVariable(label='Driver Injury Flag')
        public String isDriverInjured;
        @InvocableVariable(label='Driver Injury Description')
        public String driverInjuryDescription;

        @InvocableVariable(label='Claim Documents')
        public List<ClaimDocument> claimDocuments;        
        @InvocableVariable(label='Description of Vehicle Damage')
        public String descriptionOfDamage;
        @InvocableVariable(label='Current Vehicle Location')
        public String currentVehicleLocation;
        @InvocableVariable(label='is Vehicle Drivable')
        public String isVehicleDrivable;
        @InvocableVariable(label='Current Severity Of Damage')
        public String severityOfDamage;
    }

    

    /**
     * @description       : This is a class to represent ClaimRequest 
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 18-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class ClaimRequest {
        @InvocableVariable(label='Policy Id' description='recordId of InsurancePolicy record selected by the user')
        public String insurancePolicyId;
        @InvocableVariable(label='Policy Asset Id' description='recordId of InsurancePolicyAsset record selected by the user')
        public String insurancePolicyAssetId;
        @InvocableVariable(label='Account id' description='recordId of the linked Account')
        public String accountId;
    }

    /**
     * @description       : This is a class to represent ClaimResponse 
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 18-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class ClaimResponse {
        @InvocableVariable(label='Detailed Response' description='Detailed Request')
        public ClaimWrapper detailedResponse;
        
    }

    /**
    * @description : This method is used to invoke Claim creation
    * @author Debmallya Pathak | 14-08-2025 
    * @param requests 
    * @return List<ClaimResponse> 
    **/
    @InvocableMethod(label='invoke Claim creation')
    public static List<ClaimResponse> invokeClaimCreation(List<ClaimRequest> requests) {
        List<ClaimResponse> results = new List<ClaimResponse>();
        ClaimWrapper wrapper = new ClaimWrapper();
        wrapper.insurancePolicyId=requests[0].insurancePolicyId;
        wrapper.accountId=requests[0].accountId;
        wrapper.insurancePolicyAssetId=requests[0].insurancePolicyAssetId;
        ClaimResponse resp = new ClaimResponse();
        resp.detailedResponse = wrapper;
        results.add(resp);
        return results;
    }


}