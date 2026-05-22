package com.testflow.ai.provider;

import com.testflow.ai.entity.AiModelConfig;

import java.util.List;
import java.util.Map;

public interface AiChatProvider {
    String getProviderName();
    Map<String, Object> chat(List<Map<String, String>> messages, AiModelConfig config);
    default Map<String, Object> parseResponse(String responseBody, Integer statusCode) {
        return Map.of("content", responseBody, "usage", Map.of("total_tokens", 0));
    }
}
