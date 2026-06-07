page 33066401 "Payroll Posting Register List"
{
    PageType = List;
    SourceTable = "Payroll Posting Register";
    ApplicationArea = All;
    UsageCategory = Lists;
    Caption = 'Payroll Posting Register';

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.") { }
                field("Payroll No."; Rec."Payroll No.") { }
                field("Posting Date"; Rec."Posting Date") { }
                field("Posted By"; Rec."Posted By") { }
                field("Posting DateTime"; Rec."Posting DateTime") { }

                field("No. of Employees"; Rec."No. of Employees") { }
                field("Total Gross Amount"; Rec."Total Gross Amount") { }
                field("Total Net Amount"; Rec."Total Net Amount") { }

                field("G/L Entry From"; Rec."G/L Entry From") { }
                field("G/L Entry To"; Rec."G/L Entry To") { }

                field("Employee Entry From"; Rec."Employee Entry From") { }
                field("Employee Entry To"; Rec."Employee Entry To") { }
            }
        }
    }
}