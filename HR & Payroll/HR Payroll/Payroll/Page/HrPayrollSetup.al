page 33066376 "HRPayroll Setup"
{
    PageType = Card;
    SourceTable = "HRPayroll Setup";
    ApplicationArea = All;
    UsageCategory = Administration;

    layout
    {
        area(content)
        {
            group(General)
            {
                // field("Payroll Posting Type"; Rec."Payroll Posting Type") { }
                field("Journal Template Name"; Rec."Journal Template Name") { }
                field("Journal Batch Name"; Rec."Journal Batch Name") { }
                field("Source Code"; Rec."Source Code") { }
                field("Salary Payable Account"; Rec."Salary Payable Account") { }
                field("Salary Expense Account"; Rec."Salary Expense Account") { }
                field("Payroll No. Series"; Rec."Payroll No. Series") { }
                field("Att No Series"; Rec."Att No Series") { }
                field("Salary Payment No. Series"; Rec."Salary Payment No. Series") { }
                field("Statutory Payment No Series"; Rec."Statutory Payment No Series") { }
            }
        }
    }
}