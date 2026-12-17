package com.startline.api.dao;

import com.startline.api.entity.User;

/**
 * 用户数据访问接口。
 */
public interface UserDao {

    /**
     * 按用户名查询用户基础信息。
     */
    User findByUsername(String username);
}
