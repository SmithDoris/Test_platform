package com.testflow.system.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.testflow.common.exception.BusinessException;
import com.testflow.system.dto.OrganizationDTO;
import com.testflow.system.entity.Organization;
import com.testflow.system.mapper.OrganizationMapper;
import com.testflow.system.service.IOrganizationService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class OrganizationServiceImpl extends ServiceImpl<OrganizationMapper, Organization> implements IOrganizationService {

    @Override
    public Page<Organization> listPage(OrganizationDTO dto) {
        Page<Organization> page = new Page<>(dto.getPageNum(), dto.getPageSize());
        LambdaQueryWrapper<Organization> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(dto.getName())) {
            wrapper.like(Organization::getName, dto.getName());
        }
        wrapper.orderByAsc(Organization::getSort);
        return page(page, wrapper);
    }

    @Override
    public List<Organization> getTree() {
        List<Organization> all = list(new LambdaQueryWrapper<Organization>().orderByAsc(Organization::getSort));
        return buildTree(all, 0L);
    }

    private List<Organization> buildTree(List<Organization> all, Long parentId) {
        return all.stream()
                .filter(org -> org.getParentId().equals(parentId))
                .peek(org -> {
                    List<Organization> children = buildTree(all, org.getId());
                    if (!children.isEmpty()) {
                        try {
                            org.getClass().getDeclaredField("children").setAccessible(true);
                            org.getClass().getDeclaredField("children").set(org, children);
                        } catch (Exception e) {
                            // ignore
                        }
                    }
                })
                .collect(Collectors.toList());
    }

    @Override
    public void add(OrganizationDTO dto) {
        Organization org = new Organization();
        org.setName(dto.getName());
        org.setParentId(dto.getParentId() != null ? dto.getParentId() : 0L);
        org.setLeader(dto.getLeader());
        org.setPhone(dto.getPhone());
        org.setEmail(dto.getEmail());
        org.setSort(dto.getSort() != null ? dto.getSort() : 0);
        org.setStatus(1);
        save(org);
    }

    @Override
    public void update(OrganizationDTO dto) {
        Organization org = getById(dto.getId());
        if (org == null) {
            throw new BusinessException("组织不存在");
        }
        org.setName(dto.getName());
        org.setParentId(dto.getParentId());
        org.setLeader(dto.getLeader());
        org.setPhone(dto.getPhone());
        org.setEmail(dto.getEmail());
        org.setSort(dto.getSort());
        org.setStatus(dto.getStatus());
        updateById(org);
    }

    @Override
    public void delete(Long id) {
        removeById(id);
    }
}
