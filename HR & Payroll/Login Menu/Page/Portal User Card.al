page 33066405 "Portal Users Card"
{
    PageType = Card;
    SourceTable = "Portal Users";
    ApplicationArea = All;
    Caption = 'Portal User';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Portal Type"; Rec."Portal Type")
                {
                    ApplicationArea = All;
                }
                field("Login ID"; Rec."Login ID")
                {
                    ApplicationArea = All;
                }



                field("User Group"; Rec."User Group")
                {
                    ApplicationArea = All;
                }

                field("Block User"; Rec."Block User")
                {
                    ApplicationArea = All;
                }
            }

            group(UserDetails)
            {
                field("Emp Name"; Rec."Emp Name")
                {
                    ApplicationArea = All;
                }

                field("Student Name"; Rec."Student Name")
                {
                    ApplicationArea = All;
                }

                field("Class Code"; Rec."Class Code")
                {
                    ApplicationArea = All;
                }

                field(Department; Rec.Department)
                {
                    ApplicationArea = All;
                }

                field("Emp. HOD"; Rec."Emp. HOD")
                {
                    ApplicationArea = All;
                }
            }

            group(Security)
            {
                field(Password; Rec.Password)
                {
                    ApplicationArea = All;
                }

                field("Password Hash"; Rec."Password Hash")
                {
                    ApplicationArea = All;
                }

                field(OTP; Rec.OTP)
                {
                    ApplicationArea = All;
                }

                field("OTP Valid Upto"; Rec."OTP Valid Upto")
                {
                    ApplicationArea = All;
                }

                field("Password Req Date"; Rec."Password Req Date")
                {
                    ApplicationArea = All;
                }

                field("Pwd Last Modified"; Rec."Pwd Last Modified")
                {
                    ApplicationArea = All;
                }

                field("Token Version"; Rec."Token Version")
                {
                    ApplicationArea = All;
                }
            }

            group(LoginTracking)
            {
                field("Login Time"; Rec."Login Time")
                {
                    ApplicationArea = All;
                }

                field(IpAddress; Rec.IpAddress)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}