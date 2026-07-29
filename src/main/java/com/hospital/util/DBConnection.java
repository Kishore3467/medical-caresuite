package com.hospital.util;

import java.sql.*;

public class DBConnection {

    private static final String URL = "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=false";
    private static final String USER = "fmfadmin";
    private static final String PASSWORD = "@Azure#2025Db!";

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            return DriverManager.getConnection(URL, USER, PASSWORD);
        } catch (Exception e) {
            e.printStackTrace();
            throw new SQLException("Unable to connect to Azure MySQL");
        }
    }
}
