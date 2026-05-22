package com.testflow.api.service;

import cn.hutool.json.JSONArray;
import cn.hutool.json.JSONObject;
import cn.hutool.json.JSONUtil;
import com.testflow.api.entity.ApiDefinition;
import com.testflow.api.entity.ApiImportTask;
import com.testflow.api.mapper.ApiImportTaskMapper;
import com.testflow.api.mapper.ApiDefinitionMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Slf4j
@Service
@RequiredArgsConstructor
public class SwaggerImportService {

    private final ApiImportTaskMapper importTaskMapper;
    private final ApiDefinitionMapper apiDefinitionMapper;

    @Transactional
    public Map<String, Object> importSwagger(String content, Long projectId, String importType, String fileName, String createBy) {
        ApiImportTask task = new ApiImportTask();
        task.setName(fileName != null ? fileName : "Swagger瀵煎叆浠诲姟");
        task.setProjectId(projectId);
        task.setImportType(importType);
        task.setSourceContent(content);
        task.setFileName(fileName);
        task.setStatus(0);
        task.setCreateBy(createBy);
        importTaskMapper.insert(task);

        List<ApiDefinition> apis = new ArrayList<>();
        int successCount = 0;
        int failCount = 0;
        StringBuilder errorDetail = new StringBuilder();

        try {
            JSONObject swagger = JSONUtil.parseObj(content);
            String version = swagger.getStr("swagger");
            boolean isOpenApi3 = version == null || !version.startsWith("2.");

            if (isOpenApi3) {
                apis = parseOpenApi3(swagger, projectId);
            } else {
                apis = parseSwagger2(swagger, projectId);
            }

            for (ApiDefinition api : apis) {
                try {
                    api.setCreateBy(createBy);
                    api.setStatus(1);
                    apiDefinitionMapper.insert(api);
                    successCount++;
                } catch (Exception e) {
                    failCount++;
                    errorDetail.append("瀵煎叆API[").append(api.getName()).append("]澶辫触: ").append(e.getMessage()).append("; ");
                    log.error("Failed to import API: {}", api.getName(), e);
                }
            }
        } catch (Exception e) {
            failCount++;
            errorDetail.append("瑙ｆ瀽鏂囦欢澶辫触: ").append(e.getMessage());
            log.error("Failed to parse swagger content", e);
        }

        task.setTotalCount(apis.size());
        task.setSuccessCount(successCount);
        task.setFailCount(failCount);
        task.setErrorDetail(errorDetail.length() > 2000 ? errorDetail.substring(0, 2000) : errorDetail.toString());
        task.setStatus(1);
        importTaskMapper.updateById(task);

        return Map.of(
                "taskId", task.getId(),
                "total", apis.size(),
                "success", successCount,
                "fail", failCount,
                "errorDetail", errorDetail.toString()
        );
    }

    private List<ApiDefinition> parseOpenApi3(JSONObject swagger, Long projectId) {
        List<ApiDefinition> apis = new ArrayList<>();
        String title = swagger.getStr("info.title", "API");
        String basePath = swagger.getStr("host", "");
        Object serversObj = swagger.get("servers");
        if (serversObj instanceof cn.hutool.json.JSONArray) {
            cn.hutool.json.JSONArray servers = (cn.hutool.json.JSONArray) serversObj;
            if (!servers.isEmpty()) {
                Object first = servers.get(0);
                if (first instanceof JSONObject) {
                    basePath = ((JSONObject) first).getStr("url", "");
                }
            }
        }

        JSONObject paths = swagger.getJSONObject("paths");
        if (paths == null) return apis;

        for (String path : paths.keySet()) {
            JSONObject pathItem = paths.getJSONObject(path);
            if (pathItem == null) continue;

            Set<String> methods = Set.of("get", "post", "put", "delete", "patch", "options", "head");
            for (String method : methods) {
                if (!pathItem.containsKey(method)) continue;
                JSONObject operation = pathItem.getJSONObject(method);
                if (operation == null) continue;

                ApiDefinition api = new ApiDefinition();
                api.setProjectId(projectId);
                api.setName(operation.getStr("summary", operation.getStr("operationId", path + "_" + method.toUpperCase())));
                api.setPath(path);
                api.setMethod(method.toUpperCase());
                api.setProtocolType("HTTP");
                api.setDescription(operation.getStr("description", ""));

                JSONObject requestBody = operation.getJSONObject("requestBody");
                if (requestBody != null) {
                    JSONObject content = requestBody.getJSONObject("content");
                    if (content != null) {
                        String mediaType = content.keySet().stream().findFirst().orElse("application/json");
                        api.setContentType(mediaType);
                        JSONObject schema = content.getJSONObject(mediaType);
                        if (schema != null) {
                            api.setRequestBody(parseSchema(schema.getJSONObject("schema")));
                        }
                    }
                }

                JSONObject responses = operation.getJSONObject("responses");
                if (responses != null) {
                    StringBuilder respBody = new StringBuilder();
                    responses.forEach((code, resp) -> {
                        if (resp instanceof JSONObject) {
                            respBody.append(code).append(": ").append(((JSONObject) resp).getStr("description", "")).append("\n");
                        }
                    });
                    api.setResponseBody(respBody.toString());
                }

                JSONArray parameters = operation.getJSONArray("parameters");
                if (parameters != null && !parameters.isEmpty()) {
                    StringBuilder params = new StringBuilder();
                    for (Object p : parameters) {
                        if (p instanceof JSONObject) {
                            JSONObject param = (JSONObject) p;
                            params.append(param.getStr("name", "")).append(" (").append(param.getStr("in", "query")).append("): ")
                                    .append(param.getStr("description", "")).append(", type: ")
                                    .append(param.getStr("type", "string")).append(", required: ")
                                    .append(param.getBool("required", false)).append("\n");
                        }
                    }
                    api.setRequestParams(params.toString());
                }

                apis.add(api);
            }
        }

        log.info("Parsed {} APIs from OpenAPI 3.0 spec, base path: {}", apis.size(), basePath);
        return apis;
    }

    private List<ApiDefinition> parseSwagger2(JSONObject swagger, Long projectId) {
        List<ApiDefinition> apis = new ArrayList<>();
        String basePath = swagger.getStr("basePath", "");
        String host = swagger.getStr("host", "");
        String scheme = swagger.getStr("schemes") != null
                ? swagger.getJSONArray("schemes").getStr(0)
                : "https";
        String baseUrl = scheme + "://" + host + basePath;

        JSONObject paths = swagger.getJSONObject("paths");
        if (paths == null) return apis;

        for (String path : paths.keySet()) {
            JSONObject pathItem = paths.getJSONObject(path);
            if (pathItem == null) continue;

            Set<String> methods = Set.of("get", "post", "put", "delete", "patch", "options", "head");
            for (String method : methods) {
                if (!pathItem.containsKey(method)) continue;
                JSONObject operation = pathItem.getJSONObject(method);
                if (operation == null) continue;

                ApiDefinition api = new ApiDefinition();
                api.setProjectId(projectId);
                api.setName(operation.getStr("summary", operation.getStr("operationId", path + "_" + method.toUpperCase())));
                api.setPath(path);
                api.setMethod(method.toUpperCase());
                api.setProtocolType("HTTP");
                api.setDescription(operation.getStr("description", ""));

                Object parametersObj = operation.get("parameters");
                if (parametersObj instanceof JSONArray) {
                    JSONArray parameters = (JSONArray) parametersObj;
                    StringBuilder params = new StringBuilder();
                    StringBuilder body = new StringBuilder();
                    for (Object p : parameters) {
                        if (p instanceof JSONObject) {
                            JSONObject param = (JSONObject) p;
                            String in = param.getStr("in", "query");
                            if ("body".equals(in)) {
                                body.append(param.getStr("description", "")).append(": ")
                                        .append(param.getStr("name", "")).append("\n");
                            } else {
                                params.append(param.getStr("name", "")).append(" (").append(in).append("): ")
                                        .append(param.getStr("description", "")).append(", type: ")
                                        .append(param.getStr("type", "string")).append(", required: ")
                                        .append(param.getBool("required", false)).append("\n");
                            }
                        }
                    }
                    api.setRequestParams(params.toString());
                    api.setRequestBody(body.toString());
                }

                JSONArray responses = operation.getJSONArray("responses");
                if (responses != null) {
                    StringBuilder resp = new StringBuilder();
                    for (Object r : responses) {
                        if (r instanceof JSONObject) {
                            resp.append(((JSONObject) r).getStr("description", "")).append("\n");
                        }
                    }
                    api.setResponseBody(resp.toString());
                }

                apis.add(api);
            }
        }

        log.info("Parsed {} APIs from Swagger 2.0 spec", apis.size());
        return apis;
    }

    private String parseSchema(JSONObject schema) {
        if (schema == null) return "";
        String type = schema.getStr("type", "object");
        StringBuilder sb = new StringBuilder();
        sb.append("type: ").append(type);
        if ("object".equals(type)) {
            JSONObject props = schema.getJSONObject("properties");
            if (props != null) {
                sb.append("\nproperties:\n");
                props.forEach((name, prop) -> {
                    if (prop instanceof JSONObject) {
                        JSONObject p = (JSONObject) prop;
                        sb.append("  ").append(name).append(": ")
                                .append(p.getStr("type", "string"));
                        if (p.containsKey("description")) {
                            sb.append(" // ").append(p.getStr("description"));
                        }
                        sb.append("\n");
                    }
                });
            }
        } else if ("array".equals(type)) {
            JSONObject items = schema.getJSONObject("items");
            if (items != null) {
                sb.append("<").append(items.getStr("type", "any")).append(">");
            }
        }
        return sb.toString();
    }
}
