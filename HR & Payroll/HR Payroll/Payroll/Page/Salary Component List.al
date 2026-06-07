page 33066359 "Salary Component List"
{
    PageType = List;
    SourceTable = "Salary Component";
    ApplicationArea = All;
    UsageCategory = Lists;
    CardPageId = "Salary Component Card";
    Caption = 'Salary Components';

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field(Code; Rec.Code) { }
                field(Description; Rec.Description) { }
                field(Type; Rec.Type) { StyleExpr = GetStyleTxt; }
                field("Calculation Type"; Rec."Calculation Type") { }
                field("Statutory Type"; Rec."Statutory Type") { }
                field("Default Value"; Rec."Default Value") { }
                //field("G/L Account"; Rec."G/L Account") { }
                field("Expense G/L"; Rec."Expense G/L") { }
                field("Payable G/L"; Rec."Payable G/L") { }
            }
        }
    }
    var

        GetStyleTxt: Text;

    trigger OnOpenPage()
    begin
        GetStyleTxt := GetStyle();
    end;

    trigger OnAfterGetRecord()
    begin
        GetStyleTxt := GetStyle();
    end;

    local procedure GetStyle(): Text
    begin
        case Rec.Type of
            Rec.Type::Earning:
                exit('Favorable');   // Green

            Rec.Type::Deduction:
                exit('Attention');   // Red

            Rec.Type::EmployerContribution:
                exit('Ambiguous');   // Blue
        end;
    end;
}