/**
 * @description       : this class handles ClaimCreation
 * @author            : Debmallya Pathak
 * @group             : 
 * @last modified on  : 21-08-2025
 * @last modified by  : Debmallya Pathak
**/
public with sharing class ClaimHandler {


    private static final String CLAIM_NAME_PREFIX = 'CLM-';
    private static final Integer CLAIM_NAME_MIN = 100000;
    private static final Integer CLAIM_NAME_MAX = 999999;
    private static final String SUMMARY_SEPARATOR = ' : ';
    private static final String CLAIM_TYPE_AUTO = 'Auto';
    private static final String FNOL_CHANNEL_CHATBOT = 'Chatbot';
    private static final String CLAIM_ROLE_VICTIM = 'victim';
    private static final String CLAIM_ROLE_INVOLVED_DRIVER = 'Involved Driver';
    private static final String CLAIM_ROLE_INSURED= 'First Party Claimant;Insured';
    private static final String SUCCESS_MESSAGE = 'Claim created successfully';
    private static final String BOOLEAN_TRUE = 'true';
    private static final String MINIMUM_GREATER_THAN_MAXIMUM_EXCEPTION_MESSAGE = 'Min cannot be greater than Max';
    private static final String EMPTY_STRING = '';
    
    /**
     * @description       : this is a class to represent Driver
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 21-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class Driver {
        @AuraEnabled public String firstName;
        @AuraEnabled public String lastName;
        @AuraEnabled public String id;
    }

   

    /**
     * @description       : This is a class to represent Claim Document 
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 21-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class ClaimDocument{
        @AuraEnabled
        public String fileName;
        @AuraEnabled
        public String contentVersionId;
    }
    /**
     * @description       : This is a class to represent ClaimHandlerOutputWrapper 
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 21-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class ClaimHandlerOutputWrapper {
        @AuraEnabled
        public  String message;
        @AuraEnabled
        public   String claimId;
        @AuraEnabled
        public String claimNumber;

    }

    /**
     * @description       : This is a class to represent MemberAttributes for ClaimHandlerInputWrapper
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 21-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class MemberAttributes {
        public String adEmail;
        public String adFirstName;
        public String adLastName;
        public String adGender;
    }

    /**
    * @description this method is used to generate random number between min and max value 
    * @author Debmallya Pathak | 14-08-2025 
    * @param min 
    * @param max 
    * @return Integer 
    **/
    public static Integer getRandomNumber(Integer min, Integer max) {
    if (min > max) {
        throw new IllegalArgumentException(MINIMUM_GREATER_THAN_MAXIMUM_EXCEPTION_MESSAGE);
    }
    // Math.random() returns a decimal between 0.0 and 1.0
    return Math.round(Math.random() * (max - min) + min);
}


    /**
    * @description 
    * @author Debmallya Pathak | 12-08-2025 
    * @param jsonString 
    * @return MemberAttributes 
    **/
    public static MemberAttributes parseAttributes(String jsonString) {
        if (String.isBlank(jsonString)) {
            return null;
        }
        try {
            return (MemberAttributes) JSON.deserialize(jsonString, MemberAttributes.class);
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }


   
    /**
    * @description This method is used to get list of driver from InsurancePolicyParticipant   
    * @author Debmallya Pathak | 14-08-2025 
    * @param insurancePolicyId 
    * @return List<Driver> 
    **/
   @AuraEnabled(cacheable=true)
    public static List<Driver> getDrivers(String insurancePolicyId) {
        List<Driver> drivers = new List<Driver>();
        List<InsurancePolicyParticipant> policyParticipants = [
            SELECT Id, PrimaryParticipantContactId, vlocity_ins_fsc__AttributesSelectedValues__c 
            FROM InsurancePolicyParticipant  
            WHERE InsurancePolicyId =:insurancePolicyId 
            WITH SECURITY_ENFORCED
        ];

        for (InsurancePolicyParticipant participant : policyParticipants) {
            if (String.isNotBlank(participant.PrimaryParticipantContactId)) {
                MemberAttributes attr = parseAttributes(participant.vlocity_ins_fsc__AttributesSelectedValues__c);    
                Driver driver = new Driver();
                driver.Id = participant.Id;
                // Add null checks
                driver.firstName = (attr != null) ? attr.adFirstName : EMPTY_STRING;
                driver.lastName  = (attr != null) ? attr.adLastName  : EMPTY_STRING;
                drivers.add(driver);
            }
        }
        return drivers;
    }


    /**
    * @description this method is used to create Claim and related records 
    * @author Debmallya Pathak | 12-08-2025 
    * @param claimStr 
    * @param recordId 
    * @return ClaimHandlerOutputWrapper 
    **/
    @AuraEnabled
    public static ClaimHandlerOutputWrapper createClaim(String claimStr, String recordId){
        Savepoint sp;
        FNOLController.ClaimWrapper claimObj;
        Claim claimRecord;
        ClaimParticipant claimParticipantRecord;
        ClaimHandlerOutputWrapper output;

        sp = Database.setSavepoint();

        try {
            claimObj = (FNOLController.ClaimWrapper) JSON.deserialize(claimStr, FNOLController.ClaimWrapper.class);

            claimRecord = new Claim(
                Name = CLAIM_NAME_PREFIX + getRandomNumber(CLAIM_NAME_MIN, CLAIM_NAME_MAX),
                AccountId = recordId,
                PolicyNumberId = claimObj.insurancePolicyId,
                InsuredAssetId = claimObj.insurancePolicyAssetId,
                LossDate = claimObj.incidentDate,
                Summary = claimObj.incidentCategory + SUMMARY_SEPARATOR +
                          (String.isNotBlank(claimObj.incidentSourceFire) 
                           ? claimObj.incidentSourceFire + SUMMARY_SEPARATOR : EMPTY_STRING) +
                          claimObj.incidentDescription,
                ClaimType = CLAIM_TYPE_AUTO,
                FnolChannel = FNOL_CHANNEL_CHATBOT,
                IsDrivable = claimObj.isVehicleDrivable.equalsIgnoreCase(BOOLEAN_TRUE),
                ClaimReason=claimObj.incidentCategory + SUMMARY_SEPARATOR + claimObj.incidentDescription
            );

            Database.insert(claimRecord,true,AccessLevel.USER_MODE);

            if(claimObj.isOtherDriver){
                Account accObj = new Account(
                    FirstName = claimObj.otherDriverFirstName,
                    LastName = claimObj.otherDriverLastName
                );
                Database.insert(accObj,true,AccessLevel.USER_MODE);
                claimParticipantRecord = new ClaimParticipant(
                    ClaimId = claimRecord.Id,
                    ParticipantAccountId = accObj.Id,
                    IsInjured = claimObj.isDriverInjured.equalsIgnoreCase(BOOLEAN_TRUE),
                    Roles = CLAIM_ROLE_INVOLVED_DRIVER
                );
            } else{

                InsurancePolicyParticipant ippRecord = [SELECT PrimaryParticipantAccountId,
                                                                PrimaryParticipantContactId 
                                                        FROM InsurancePolicyParticipant 
                                                        WHERE Id = :claimObj.driverAccountId
                                                        AND InsurancePolicyId = :claimObj.insurancePolicyId
                                                        WITH SECURITY_ENFORCED
                                                        LIMIT 1];
                

                claimParticipantRecord = new ClaimParticipant(
                    ClaimId = claimRecord.Id,
                    InsurancePolicyParticipantId = claimObj.driverAccountId,
                    ParticipantAccountId = ippRecord?.PrimaryParticipantAccountId,
                    ParticipantContactId = ippRecord?.PrimaryParticipantContactId,
                    IsInjured = claimObj.isDriverInjured.equalsIgnoreCase(BOOLEAN_TRUE),
                    Roles = CLAIM_ROLE_INSURED
                );
            }
            
           
            Database.insert(claimParticipantRecord, true,AccessLevel.USER_MODE);

            output = new ClaimHandlerOutputWrapper();
            output.claimId = claimRecord.Id;
            output.claimNumber = claimRecord.Name;
            output.message = SUCCESS_MESSAGE;
            return output;

        } catch (Exception e) {
            Database.rollback(sp);
            throw new AuraHandledException(e.getMessage());
        }
    }

    
    /**
    * @description This method is used to get policy name from insurance policy
    * @author Debmallya Pathak | 21-08-2025 
    * @param insurancePolicyId 
    * @return String 
    **/
    @AuraEnabled(cacheable=true)
    public static String getPolicyName(String insurancePolicyId) {
        List<InsurancePolicy> policyList = [
            SELECT Id, Name
            FROM InsurancePolicy  
            WHERE Id =:insurancePolicyId 
            WITH SECURITY_ENFORCED
        ];

        if(policyList.size() <= 0) {
            return null;
        }
        return policyList[0].Name;

    }
 
}