/**
 * @description       : this class is handler method to generate quote Summarization 
 * @author            : Debmallya Pathak
 * @group             : 
 * @last modified on  : 22-08-2025
 * @last modified by  : Debmallya Pathak
**/
public with sharing class QuoteSummarizationHandler {

    /**
    * @description this methoid is used to generate quote Summary
    * @author Debmallya Pathak | 22-08-2025 
    * @param requests 
    * @return List<QuoteSummaryResponse> 
    **/
    public static List<QuoteSummarizationController.QuoteSummaryResponse> generateQuoteSummary(List<QuoteSummarizationController.QuoteSummaryRequest> requests) {
        // Step 1: Prepare Quote input
        List<QuoteSummarizationController.QuoteSummaryResponse> responses = new List<QuoteSummarizationController.QuoteSummaryResponse>();
        Map<Boolean, String> quoteTemplate= new Map<Boolean, String>();
        Map<String, String> quote = new Map<String, String>();
        Quote quoteRecord;
        ConnectApi.WrappedValue quoteValue = new ConnectApi.WrappedValue();
        Map<String, ConnectApi.WrappedValue> inputParams = new Map<String, ConnectApi.WrappedValue>();
        ConnectApi.EinsteinPromptTemplateGenerationsInput executeTemplateInput = new ConnectApi.EinsteinPromptTemplateGenerationsInput();
        Id quoteId = requests[0].quoteId;
       
        if (quoteId == null) {
            return responses; 
        }
        quoteRecord = [SELECT Id,
                                    quoteType__c
                        FROM Quote 
                        WHERE Id = :quoteId 
                        WITH SECURITY_ENFORCED
                        LIMIT 1];

        if (quoteRecord == null) {
            return responses; // Return empty list if no quote record is found
        }
        quoteTemplate.put(quoteRecord.quoteType__c.equals(QuoteSummarizationController.MULTI_AUTO),QuoteSummarizationController.QUOTE_FORMATTER);
        quoteTemplate.put(quoteRecord.quoteType__c.equals(QuoteSummarizationController.LEVEL_TERM_LIFE),QuoteSummarizationController.QUOTE_FORMATTER_LIFE);
        
        
        quote.put(QuoteSummarizationController.ID, quoteId); 
        
        quoteValue.value = quote;
        inputParams.put(QuoteSummarizationController.INPUT_QUOTE, quoteValue);

        // Step 2: Configure prompt template input
        executeTemplateInput.additionalConfig = new ConnectApi.EinsteinLlmAdditionalConfigInput();
        executeTemplateInput.additionalConfig.applicationName = QuoteSummarizationController.PROMPT_BUILDER_PREVIEW;
        executeTemplateInput.isPreview = false;
        executeTemplateInput.inputParams = inputParams;

        // Step 3: Execute template and get generations
        ConnectApi.EinsteinPromptTemplateGenerationsRepresentation generationsOutput =
            ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate(
                quoteTemplate.get(true),
                executeTemplateInput
            );

        // Step 4: Clean the response and parse JSON
        if (generationsOutput != null && !generationsOutput.generations.isEmpty()) {
            String responseText = generationsOutput.generations[0].text;
            
            String cleanJson = responseText
                .replaceFirst(QuoteSummarizationController.JSON_IDENTIFIER_REGEX, QuoteSummarizationController.EMPTY_STRING)
                .replaceFirst(QuoteSummarizationController.SPACE_IDENTIFIER_REGEX, QuoteSummarizationController.EMPTY_STRING);
            string jsonText = cleanJson.replace(QuoteSummarizationController.CURRENCY_KEY, QuoteSummarizationController.CURRENCY_CODE_KEY);

            QuoteSummaryWrapper summary = (QuoteSummaryWrapper) JSON.deserialize(jsonText, QuoteSummaryWrapper.class);
            responses.add(new QuoteSummarizationController.QuoteSummaryResponse(summary));
            
    
        }
        return responses;
    }
}