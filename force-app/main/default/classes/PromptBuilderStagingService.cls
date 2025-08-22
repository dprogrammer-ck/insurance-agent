/**
 * @description       : th 
 * @author            : Debmallya Pathak
 * @group             : 
 * @last modified on  : 21-08-2025
 * @last modified by  : Debmallya Pathak
**/
public with sharing class PromptBuilderStagingService {


    public static final String CLAIM_DOCUMENT_ANALYZER_PROMPT = 'Claim_Image_Analyzer_Multi_Auto';
    public class PromptOutput {
        @AuraEnabled
        public  String isVehicleDrivable;
        @AuraEnabled
        public   String severityOfDamage;
        @AuraEnabled
        public String description;

    }
    
    /**
    * @description : Creates a staging record, attaches files, invokes Prompt Builder, then deletes staging record.
    * @author Debmallya Pathak | 21-08-2025 
    * @param contentVersionIds 
    * @return PromptOutput 
    **/
    @AuraEnabled
    public static PromptOutput stageFilesInvokePromptAndCleanup(
        List<Id> contentVersionIds    ) {
        if (contentVersionIds == null || contentVersionIds.isEmpty()) {
            throw new IllegalArgumentException('At least one ContentVersionId is required');
        }
        // 1. Create staging record
        Claim_Staging__c staging = new Claim_Staging__c(Name = 'PromptStaging_' + Datetime.now().getTime());
        insert staging;
        
        try {
            // 2. Link each ContentVersion to staging record
            List<ContentDocumentLink> links = new List<ContentDocumentLink>();
            // Map ContentVersionId -> ContentDocumentId
            Map<Id, ContentVersion> cvMap = new Map<Id, ContentVersion>(
                [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id IN :contentVersionIds]
            );
            for (Id cvId : contentVersionIds) {
                ContentVersion cv = cvMap.get(cvId);
                if (cv != null) {
                    links.add(new ContentDocumentLink(
                        ContentDocumentId = cv.ContentDocumentId,
                        LinkedEntityId   = staging.Id,
                        ShareType        = 'V',
                        Visibility       = 'AllUsers'
                    ));
                }
            }
            if (!links.isEmpty()) {
                insert links;
            }
            
            // 3. Invoke Prompt Builder Flex template using staging record
            Map<String, ConnectApi.WrappedValue> inputParams = new Map<String, ConnectApi.WrappedValue>();
            Map<String, String> recordMap = new Map<String, String>{
                'id' => staging.Id
            };

            ConnectApi.WrappedValue stagingInput = new ConnectApi.WrappedValue();
            // Assign the map, not the raw Id
            stagingInput.value = recordMap;
            inputParams.put('Input:Temporary_Claim', stagingInput);
            
            ConnectApi.EinsteinPromptTemplateGenerationsInput promptInput =
                new ConnectApi.EinsteinPromptTemplateGenerationsInput();
            promptInput.inputParams = inputParams;
            promptInput.additionalConfig = new ConnectApi.EinsteinLlmAdditionalConfigInput();
            promptInput.additionalConfig.numGenerations = 1;
            promptInput.additionalConfig.applicationName = 'PromptBuilderPreview';

            promptInput.isPreview = false;
            
            ConnectApi.EinsteinPromptTemplateGenerationsRepresentation response =
                ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate(
                    CLAIM_DOCUMENT_ANALYZER_PROMPT,
                    promptInput
                );
            
            String resultText = '';
            String cleanJson = '';
            if (response != null && !response.generations.isEmpty()) {
                resultText = response.generations[0].text;
                cleanJson = resultText
                .replaceFirst('(?i)^```json\\s*', '')
                .replaceFirst('\\s*```$', '');
            }

            PromptOutput output = (PromptOutput) JSON.deserialize(cleanJson, PromptOutput.class);
            return output;
        }catch(Exception e){
            PromptOutput output = new PromptOutput();
            output.description = 'Image unclear. Unable to assess.';
            output.isVehicleDrivable = 'no';
            output.severityOfDamage = 'Major';
            return output;
        }
         finally {
            // 4. Cleanup: delete staging record and its file links
            // Deleting the staging record automatically deletes its ContentDocumentLinks
            delete staging;
        }
    }
}
