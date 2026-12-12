/*
 * Local Development Database Setup Script (FAKE DATA ONLY)
 * ======================================================
 * Creates the local [StudentManagement] database, schema, and synthetic seed rows
 * derived directly from MainWindow.xaml.cs, MainWindow.xaml, and README.md.
 *
 * Schema discrepancies observed across code, XAML, and README.md:
 * 1. Student table name:
 *    - MainWindow.xaml.cs uses [Students] in GetStudentData() and AddOrUpdate_Button(),
 *      and README.md documents [Students].
 *    - MainWindow.xaml.cs uses [Student] in DeleteStudent() and UpdateStudent()
 *      (and unused StudentManagementDataSet.xsd also targets dbo.Student).
 *    - Workaround here: real table dbo.Students + temporary synonym dbo.Student.
 * 2. Student course column:
 *    - MainWindow.xaml.cs reads row["Courses"] and writes column [Courses] in INSERT/UPDATE,
 *      matching README.md (Courses NVARCHAR(255)).
 *    - MainWindow.xaml DataViewerList binds to {Binding Path=Course} (singular),
 *      which does not match [Courses] until fixed in Phase 4 (task 4.14).
 * 3. Student PhoneNumber type:
 *    - README.md defines PhoneNumber NVARCHAR(15), and AddOrUpdate_Button() passes text.
 *    - UpdateStudent() calls int.Parse(PhoneNumber_TextBox.Text), which overflows Int32
 *      on 10-digit numbers >= 2147483648 (known bug, fixed in task 4.15), and unused
 *      StudentManagementDataSet.xsd types PhoneNumber as xs:int.
 * 4. Student DOB format/type:
 *    - README.md defines DOB DATE, and UpdateStudent() passes DateTime.Parse(DOB_TextBox.Text).
 *    - AddOrUpdate_Button() passes DOB_TextBox.Text as string (validated as MM/DD/YYYY),
 *      while Edit_Click() populates the textbox with row["DOB"].ToString().
 * 5. Course Credit vs Credits:
 *    - MainWindow.xaml.cs AddCourse_Button() inserts into [Credit] (singular) on [Courses],
 *      matching README.md (Credit INT), though it sends Credits_Textbox.Text as string.
 *    - MainWindow.xaml CourseDataViewerList binds to {Binding Path= Credits} (plural),
 *      which does not match [Credit] until fixed in Phase 4 (task 4.14).
 */

IF DB_ID(N'StudentManagement') IS NULL
BEGIN
    CREATE DATABASE [StudentManagement];
END
GO

USE [StudentManagement];
GO

IF OBJECT_ID(N'dbo.Students', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Students
    (
        Id           INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Students PRIMARY KEY,
        FirstName    NVARCHAR(100) NOT NULL,
        LastName     NVARCHAR(100) NOT NULL,
        Address      NVARCHAR(255) NOT NULL,
        EmailAddress NVARCHAR(255) NULL,
        DOB          DATE NOT NULL,
        FatherName   NVARCHAR(100) NOT NULL,
        MotherName   NVARCHAR(100) NOT NULL,
        Occupation   NVARCHAR(100) NULL,
        -- README.md specifies NVARCHAR(15) for 10-digit phone numbers stored as text.
        -- Known bug: UpdateStudent() in MainWindow.xaml.cs calls int.Parse(PhoneNumber_TextBox.Text),
        -- which overflows Int32 on 10-digit numbers >= 2147483648 (to be fixed in task 4.15).
        PhoneNumber  NVARCHAR(15) NOT NULL,
        Courses      NVARCHAR(255) NULL
    );
END
GO

-- Temporary synonym so existing queries targeting both dbo.Students and dbo.Student
-- operate on the same underlying table.
-- This synonym is temporary and goes away when task 4.13 unifies table names.
IF OBJECT_ID(N'dbo.Student') IS NULL
BEGIN
    CREATE SYNONYM dbo.Student FOR dbo.Students;
END
GO

IF OBJECT_ID(N'dbo.Courses', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Courses
    (
        Id         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Courses PRIMARY KEY,
        CourseId   NVARCHAR(50) NOT NULL,
        Name       NVARCHAR(100) NOT NULL,
        -- AddCourse_Button() inserts into [Credit] (singular), matching README.md.
        -- Mismatch: MainWindow.xaml binds CourseDataViewerList to {Binding Path= Credits} (plural).
        Credit     INT NULL,
        Instructor NVARCHAR(100) NOT NULL,
        Duration   NVARCHAR(50) NULL
    );
END
GO

-- Seed 5 fake courses only when dbo.Courses is empty.
IF NOT EXISTS (SELECT 1 FROM dbo.Courses)
BEGIN
    INSERT INTO dbo.Courses (CourseId, Name, Credit, Instructor, Duration)
    VALUES
        (N'CS101', N'Introduction to Computing', 3, N'Alan Vance',     N'12 Weeks'),
        (N'CS102', N'Object Oriented Design',    4, N'Priya Nair',     N'16 Weeks'),
        (N'DB201', N'Relational Databases',      3, N'Marcus Chen',    N'14 Weeks'),
        (N'SE204', N'Desktop UI Engineering',    4, N'Hannah Brooks',  N'16 Weeks'),
        (N'CS301', N'Software Testing Basics',   3, N'David Morales',  N'10 Weeks');
END
GO

-- Seed 8 fake students only when dbo.Students is empty.
-- DOB values use MM/DD/YYYY strings (the format ValidDOB() expects) converted with style 101 for DATE.
IF NOT EXISTS (SELECT 1 FROM dbo.Students)
BEGIN
    INSERT INTO dbo.Students
        (FirstName, LastName, Address, EmailAddress, DOB, FatherName, MotherName, Occupation, PhoneNumber, Courses)
    VALUES
        (N'Aarav',  N'Sharma',  N'101 Maple Lane, Springfield',  N'aarav.sharma@example.com',  CONVERT(DATE, '03/15/2003', 101), N'Rajesh Kumar Sharma',  N'Sunita Devi Sharma',   N'Software Engineer',   N'9800000101', N'CS101'),
        (N'Maya',   N'Patel',   N'204 Oak Avenue, Riverdale',    N'maya.patel@example.com',    CONVERT(DATE, '07/22/2002', 101), N'Vikram Patel',         N'Meena Kumari Patel',   N'School Teacher',      N'9800000102', N'CS102'),
        (N'Liam',   N'Carter',  N'318 Pine Street, Oakwood',     N'liam.carter@example.com',   CONVERT(DATE, '11/09/2004', 101), N'Thomas Lee Carter',    N'Claire Marie Carter',  N'Civil Engineer',      N'2025550103', N'DB201'),
        (N'Elena',  N'Brooks',  N'422 Cedar Road, Fairview',     N'elena.brooks@example.com',  CONVERT(DATE, '01/30/2003', 101), N'Robert Paul Brooks',   N'Laura Ann Brooks',     N'Graphic Designer',    N'2025550104', N'SE204'),
        (N'Noah',   N'Bennett', N'509 Birch Drive, Lakewood',    N'noah.bennett@example.com',  CONVERT(DATE, '05/14/2001', 101), N'Samuel Bennett',       N'Grace Ellen Bennett',  N'Small Business Owner',N'2025550105', N'CS301'),
        (N'Sofia',  N'Reed',    N'615 Elm Court, Brookside',     N'sofia.reed@example.com',    CONVERT(DATE, '09/04/2004', 101), N'Daniel James Reed',    N'Teresa Lynn Reed',     N'Registered Nurse',    N'2025550106', N'CS101'),
        (N'Ethan',  N'Ward',    N'730 Willow Way, Greenfield',   N'ethan.ward@example.com',    CONVERT(DATE, '12/19/2002', 101), N'Arthur Ward',          N'Evelyn Rose Ward',     N'Accountant',          N'9800000107', N'DB201'),
        (N'Nora',   N'Hayes',   N'844 Spruce Place, Westview',   N'nora.hayes@example.com',    CONVERT(DATE, '06/27/2003', 101), N'Kenneth Ray Hayes',    N'Monica Jean Hayes',    N'Lab Technician',      N'9800000108', N'SE204');
END
GO
