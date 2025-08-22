/**
 * @description       : 
 * @author            : Debmallya Pathak
 * @group             : 
 * @last modified on  : 21-08-2025
 * @last modified by  : Debmallya Pathak
**/
public with sharing class AccidentClassificationController {

    // 🔹 Static final variables (no literals inline)
    public static final String CLAIM_DOCUMENT_ANALYZER_PROMPT = 'Claim_Image_Analyzer_Multi_Auto';
    private static final String ERR_MSG_NO_CONTENT = 'At least one ContentVersionId is required';
    private static final String STAGING_NAME_PREFIX = 'PromptStaging_';
    private static final String LINK_SHARE_TYPE = 'V';
    private static final String LINK_VISIBILITY = 'AllUsers';
    private static final String PROMPT_INPUT_KEY = 'Input:Temporary_Claim';
    private static final String PROMPT_APP_NAME = 'PromptBuilderPreview';
    private static final String DEFAULT_DESC = 'Image unclear. Unable to assess.';
    private static final String DEFAULT_DRIVABLE = 'no';
    private static final String DEFAULT_SEVERITY = 'Major';

    /**
     * @description       : 
     * @author            : Debmallya Pathak
     * @group             : 
     * @last modified on  : 21-08-2025
     * @last modified by  : Debmallya Pathak
    **/
    public class PromptOutputWrapper {
        @AuraEnabled public String isVehicleDrivable;
        @AuraEnabled public String severityOfDamage;
        @AuraEnabled public String description;
    }

    /**
    * @description 
    * @author Debmallya Pathak | 21-08-2025 
    * @param contentVersionIds 
    * @return PromptOutputWrapper 
    **/
    @AuraEnabled
    public static PromptOutputWrapper stageFilesInvokePromptAndCleanup(List<Id> contentVersionIds) {
        if (contentVersionIds == null || contentVersionIds.isEmpty()) {
            throw new IllegalArgumentException(ERR_MSG_NO_CONTENT);
        }

        Claim_Staging__c staging = createStagingRecord();

        try {
            linkFilesToStaging(staging.Id, contentVersionIds);
            String cleanJson = invokePromptAndGetResponse(staging.Id);
            return parsePromptResponse(cleanJson);
        } catch (Exception e) {
            return getDefaultOutput();
        } finally {
            Database.delete(staging,true,AccessLevel.USER_MODE) // cleanup
        }
    }

    /**
    * @description 
    * @author Debmallya Pathak | 21-08-2025 
    * @return Claim_Staging__c 
    **/
    private static Claim_Staging__c createStagingRecord() {
        Claim_Staging__c staging = new Claim_Staging__c(
            Name = STAGING_NAME_PREFIX + Datetime.now().getTime()
        );
        Database.insert(staging,true,AccessLevel.USER_MODE);
        return staging;
    }


    /**
    * @description 
    * @author Debmallya Pathak | 21-08-2025 
    * @param stagingId 
    * @param contentVersionIds 
    **/
    private static void linkFilesToStaging(Id stagingId, List<Id> contentVersionIds) {
        Map<Id, ContentVersion> cvMap = new Map<Id, ContentVersion>(
            [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :contentVersionIds]
        );

        List<ContentDocumentLink> links = new List<ContentDocumentLink>();
        for (Id cvId : contentVersionIds) {
            ContentVersion cv = cvMap.get(cvId);
            if (cv != null) {
                links.add(new ContentDocumentLink(
                    ContentDocumentId = cv.ContentDocumentId,
                    LinkedEntityId = stagingId,
                    ShareType = LINK_SHARE_TYPE,
                    Visibility = LINK_VISIBILITY
                ));
            }
        }
        if (!links.isEmpty()) {
            Database.insert(links,true,AccessLevel.USER_MODE);
        }
    }

    /**
    * @description 
    * @author Debmallya Pathak | 21-08-2025 
    * @param stagingId 
    * @return String 
    **/
    private static String invokePromptAndGetResponse(Id stagingId) {
        Map<String, ConnectApi.WrappedValue> inputParams = new Map<String, ConnectApi.WrappedValue>();
        ConnectApi.WrappedValue stagingInput = new ConnectApi.WrappedValue();
        stagingInput.value = new Map<String, String>{ 'id' => stagingId };
        inputParams.put(PROMPT_INPUT_KEY, stagingInput);

        ConnectApi.EinsteinPromptTemplateGenerationsInput promptInput = new ConnectApi.EinsteinPromptTemplateGenerationsInput();
        promptInput.inputParams = inputParams;
        promptInput.additionalConfig = new ConnectApi.EinsteinLlmAdditionalConfigInput();
        promptInput.additionalConfig.numGenerations = 1;
        promptInput.additionalConfig.applicationName = PROMPT_APP_NAME;
        promptInput.isPreview = false;

        ConnectApi.EinsteinPromptTemplateGenerationsRepresentation response =
            ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate(
                CLAIM_DOCUMENT_ANALYZER_PROMPT,
                promptInput
            );

        if (response != null && !response.generations.isEmpty()) {
            String resultText = response.generations[0].text;
            return resultText
                .replaceFirst('(?i)^```json\\s*', '')
                .replaceFirst('\\s*```$', '');
        }
        return null;
    }

    /**
    * @description 
    * @author Debmallya Pathak | 21-08-2025 
    * @param cleanJson 
    * @return PromptOutputWrapper 
    **/
    private static PromptOutputWrapper parsePromptResponse(String cleanJson) {
        if (String.isNotBlank(cleanJson)) {
            return (PromptOutputWrapper) JSON.deserialize(cleanJson, PromptOutputWrapper.class);
        }
        return getDefaultOutput();
    }

    
    /**
    * @description  
    * @author Debmallya Pathak | 21-08-2025 
    * @return PromptOutputWrapper 
    **/
    private static PromptOutputWrapper getDefaultOutput() {
        PromptOutputWrapper output = new PromptOutputWrapper();
        output.description = DEFAULT_DESC;
        output.isVehicleDrivable = DEFAULT_DRIVABLE;
        output.severityOfDamage = DEFAULT_SEVERITY;
        return output;
    }
}
