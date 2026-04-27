tableextension 50200 "PTE_B Item Ext. App2" extends Item
{
    fields
    {
        field(50200; "PTE_B Description 3"; Text[100])
        {
            Caption = 'Description 3';
            DataClassification = CustomerContent;
        }
        modify("No.")
        {
            Caption = 'Article No.';
        }
        modify("PTE_A External Item No.")
        {
            Caption = 'Endcustomer Item No.';
        }
        modify("PTE_A External Item No. 2")
        {
            Caption = 'Wholesale No.';
        }
    }
}
