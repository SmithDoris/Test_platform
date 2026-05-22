package com.testflow.system.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.testflow.system.entity.User;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface UserMapper extends BaseMapper<User> {
}
