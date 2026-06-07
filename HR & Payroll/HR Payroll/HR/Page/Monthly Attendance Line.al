// page 33066401 "Monthly Attendance Line"
// {
//     PageType = List;
//     ApplicationArea = All;
//     UsageCategory = Lists;
//     SourceTable = "Monthly Attendance";
//     CardPageId = "Monthly Attendance Process";
//     Editable = false;
//     layout
//     {
//         area(Content)
//         {
//             repeater(GroupName)
//             {
//                 field(No; Rec.No)
//                 {

//                 }
//                 field("Attendance Cycle Code"; Rec."Attendance Cycle Code") { }
//                 field("Att Start Date"; Rec."Att Start Date") { }
//                 field("Att End Date"; Rec."Att End Date") { }
//                 field("Posting Date"; Rec."Posting Date") { }
//             }
//         }
//         area(Factboxes)
//         {

//         }
//     }

//     actions
//     {
//         area(Processing)
//         {
//             action(ActionName)
//             {

//                 trigger OnAction()
//                 begin

//                 end;
//             }
//         }
//     }
// }