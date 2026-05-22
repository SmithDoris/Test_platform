package com.testflow.api.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.IService;
import com.testflow.api.entity.ApiScenario;

public interface IApiScenarioService extends IService<ApiScenario> {
    Page<ApiScenario> listPage(ApiScenario dto);
    void add(ApiScenario dto);
    void update(ApiScenario dto);
    void delete(Long id);
}
