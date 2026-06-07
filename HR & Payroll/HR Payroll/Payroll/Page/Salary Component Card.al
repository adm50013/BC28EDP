// page 33066360 "Salary Component Card"
// {
//     PageType = Card;
//     SourceTable = "Salary Component";
//     ApplicationArea = All;
//     Caption = 'Salary Component';

//     layout
//     {
//         area(content)
//         {
//             group(General)
//             {
//                 field(Code; Rec.Code) { }
//                 field(Description; Rec.Description) { }
//                 field("Is PF"; Rec."Is PF") { }
//                 field("Is ESI"; Rec."Is ESI") { }
//                 field("Statutory Type"; Rec."Statutory Type") { }
//                 field("Contribution Type"; Rec."Contribution Type") { }
//             }

//             group(Setup)
//             {
//                 field(Type; Rec.Type) { }
//                 field("Calculation Type"; Rec."Calculation Type") { }
//                 field("Default Value"; Rec."Default Value") { }
//             }

//             group(Posting)
//             {
//                 field("G/L Account"; Rec."G/L Account") { }
//             }
//         }
//     }
// }
page 33066360 "Salary Component Card"
{
    PageType = Card;
    SourceTable = "Salary Component";
    ApplicationArea = All;
    Caption = 'Salary Component';

    layout
    {
        area(content)
        {
            group(General)
            {
                field(Code; Rec.Code) { }
                field(Description; Rec.Description) { }
                field(Type; Rec.Type)
                {


                    StyleExpr = GetStyleTxt;
                    trigger OnValidate()
                    begin

                    end;
                }
            }

            group(Calculation)
            {
                field("Calculation Type"; Rec."Calculation Type") { }
                field("Default Value"; Rec."Default Value") { }
            }

            group(Statutory)
            {
                field("Statutory Type"; Rec."Statutory Type") { }
                field("Contribution Type"; Rec."Contribution Type") { }
            }

            group(Posting)
            {
                field("Expense G/L"; Rec."Expense G/L")
                {
                    Editable = (Rec.Type = Rec.Type::Earning) or (Rec.Type = Rec.Type::EmployerContribution);
                }
                field("Payable G/L"; Rec."Payable G/L")
                {

                    Editable = (Rec.Type = Rec.Type::Deduction) or (Rec.Type = Rec.Type::EmployerContribution);
                }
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