public with sharing class FNOLClaimController {

    public static String isVehicleDrivable;
    public static  String severityOfDamage;

    public class ClaimWrapper {
        @InvocableVariable(label='Incident Description')
        public String incidentDescription;
        @InvocableVariable(label='Incident Description Category')
        public String incidentDescriptionCategory;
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
    }

    public class ClaimDocument{
        @InvocableVariable(label='File Name')
        public String fileName;
        @InvocableVariable(label='Content Version Id')
        public String contentVersionId;
    }

    public class ClaimRequest {
        @InvocableVariable(label='Detailed Request' description='Detailed Request')
        public ClaimWrapper detailedRequest;
        @InvocableVariable(label='Policy Id' description='recordId of InsurancePolicy record selected by the user')
        public String insurancePolicyId;
        @InvocableVariable(label='Policy Asset Id' description='recordId of InsurancePolicyAsset record selected by the user')
        public String insurancePolicyAssetId;
    }
    public class ClaimResponse {
        @InvocableVariable(label='Response')
        public String response;
    }

    @InvocableMethod(label='Create Claim')
    public static List<ClaimResponse> createClaim(List<ClaimRequest> requests) {
        List<ClaimResponse> results = new List<ClaimResponse>();
        System.debug(requests);
        return results;
    }


}