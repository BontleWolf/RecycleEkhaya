package za.ac.tut.db;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBManager 
{   
    // Local MySQL Database Configuration
    private static final String DB_IP = "10.2.46.117";
    private static final String DB_PORT = "3306";
    private static final String DB_NAME = "ekhaya_recycle_db";
    private static final String URL = "jdbc:mysql://" + DB_IP + ":" + DB_PORT + "/" + DB_NAME + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASS = "Tumiso@2005";
    
    static 
    {
        try 
        {
            System.out.println("Loading MySQL driver...");
            Class.forName("com.mysql.cj.jdbc.Driver");
            System.out.println("MySQL driver loaded successfully!");
        } 
        catch (ClassNotFoundException e) 
        {
            System.err.println("ERROR: MySQL JDBC Driver not found!");
            System.err.println("Please add mysql-connector-java-8.0.17.jar to WEB-INF/lib");
            System.err.println("Current classpath: " + System.getProperty("java.class.path"));
            e.printStackTrace();
        }
    }
    
    public static Connection getConnection() throws SQLException 
    {
        try 
        {
            System.out.println("Attempting connection to: " + URL);
            Connection conn = DriverManager.getConnection(URL, USER, PASS);
            System.out.println("Database connected successfully!");
            return conn;
        } 
        catch (SQLException e) 
        {
            System.err.println("ERROR: Failed to connect to database!");
            System.err.println("Error Code: " + e.getErrorCode());
            System.err.println("Error Message: " + e.getMessage());
            System.err.println("SQL State: " + e.getSQLState());
            throw e;
        }
    }
}