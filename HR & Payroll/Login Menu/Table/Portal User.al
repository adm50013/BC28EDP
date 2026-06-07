table 33066388 "Portal Users"
{
    Caption = 'Portal Users';
    DataPerCompany = false;

    DrillDownPageId = "Portal Users List";
    LookupPageId = "Portal Users List";

    fields
    {
        // ==============================
        // Primary Information
        // ==============================

        field(1; "Login ID"; Code[20])
        {
            Caption = 'Login ID';

            TableRelation =
                if ("Portal Type" = const(Employee)) Employee."No."
            else if ("Portal Type" = const(Student)) Customer."No.";

            trigger OnValidate()
            var
                EmployeeRec: Record Employee;
                CustomerRec: Record Customer;
            begin
                if "Portal Type" = "Portal Type"::Student then begin
                    if CustomerRec.Get("Login ID") then
                        Guid := CustomerRec.SystemId;
                end else
                    if EmployeeRec.Get("Login ID") then
                        Guid := EmployeeRec.SystemId;
            end;
        }

        field(2; Password; Text[250])
        {
            Caption = 'Password';

            trigger OnValidate()
            begin
                if "Password Hash" <> '' then
                    "Password Hash" := '';
            end;
        }

        field(3; "Password Hash"; Text[250])
        {
            Caption = 'Password Hash';
            Editable = false;
            DataClassification = CustomerContent;
        }

        field(4; "Portal Type"; Option)
        {
            Caption = 'Portal Type';
            OptionMembers = " ",Student,Alumni,Employee,Parent;
            OptionCaption = ' ,Student,Alumni,Employee,Parent';
        }

        field(5; "User Group"; Code[20])
        {
            Caption = 'User Group';
            TableRelation = "Portal User Group";
        }

        field(6; Guid; Guid)
        {
            Caption = 'System Id';
        }

        field(7; "Token Version"; Integer)
        {
            Caption = 'Token Version';
        }

        // ==============================
        // User Details
        // ==============================

        field(10; "Emp Name"; Text[250])
        {
            Caption = 'Employee Name';
            Editable = false;
            FieldClass = FlowField;

            CalcFormula =
                lookup(Employee."First Name"
                where("No." = field("Login ID")));
        }

        field(11; "Student Name"; Text[100])
        {
            Caption = 'Student Name';
            Editable = false;
            FieldClass = FlowField;

            CalcFormula =
                lookup(Customer.Name
                where("No." = field("Login ID")));
        }

        field(12; "Class Code"; Code[30])
        {
            Caption = 'Class Code';
            Editable = false;
            FieldClass = FlowField;

            CalcFormula =
                lookup(Customer."Customer Posting Group"
                where("No." = field("Login ID")));
        }

        field(13; Department; Code[20])
        {
            Caption = 'Department';
            Editable = false;
            FieldClass = FlowField;

            CalcFormula =
                lookup(Employee."Global Dimension 1 Code"
                where("No." = field("Login ID")));
        }

        field(14; "Alumni Full Name"; Text[100])
        {
            Caption = 'Alumni Full Name';
        }

        field(15; "Emp. HOD"; Boolean)
        {
            Caption = 'HOD';
        }

        // ==============================
        // Security
        // ==============================

        field(20; "Block User"; Boolean)
        {
            Caption = 'Block User';
        }

        field(21; OTP; Code[6])
        {
            Caption = 'OTP';
            DataClassification = ToBeClassified;
        }

        field(22; "OTP Valid Upto"; DateTime)
        {
            Caption = 'OTP Valid Upto';
            DataClassification = ToBeClassified;
        }

        field(23; "Password Req Date"; DateTime)
        {
            Caption = 'Password Request Date';
        }

        field(24; "Pwd Last Modified"; DateTime)
        {
            Caption = 'Password Last Modified';
        }

        // ==============================
        // Login Tracking
        // ==============================

        field(30; "Login Time"; DateTime)
        {
            Caption = 'Login Time';
        }

        field(31; IpAddress; Code[30])
        {
            Caption = 'IP Address';
        }
    }

    keys
    {
        key(PK; "Login ID")
        {
            Clustered = true;
        }

        key(GuidKey; Guid)
        {
            Unique = true;
        }

        key(UserGroupKey; "User Group")
        {
        }

        key(PortalTypeKey; "Portal Type")
        {
        }
    }
}