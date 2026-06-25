#!/bin/bash	
touch customers.txt products.txt bills.txt bill_items.txt
view_customers() {
	cat -n customers.txt
}

view_products() {
	cat -n products.txt
}

product_management(){
	read -p "Enter the product ID to Add or Update!! : " pid
	if grep -iq "^$pid|" products.txt
	then 
		
		product=$(grep -i "^$pid" products.txt)
		pname=$(echo "$product" | cut -d'|' -f2)
		current_price=$(echo "$product" | cut -d'|' -f3)
		current_stock=$(echo "$product" | cut -d'|' -f4)
		echo "Product Name  : $pname"
		echo "Currect Price : $current_price"
		echo "Current Stock : $current_stock"
		
		read -p "Enter the Price amount: " price
		read -p "Enter the Arrived Stock Value :" stock
		new_stock=$((current_stock + stock))
		awk -F'|' -v pid="$pid" -v stock="$new_stock" -v price="$price" '
		BEGIN { OFS="|" }
		$1==pid{
			$3=price
			$4=stock
		}
		{
			print
		}
		' products.txt > temp.txt
		
		mv temp.txt products.txt
		
		echo "Updated Successfully"
	
	else 
		read -p "Enter Product Name : " pname
		read -p "Enter Price : " price
		read -p "Enter Stock : " stock
		
		echo "$pid|$pname|$price|$stock" >> products.txt
		echo "New Products Added Successfully"
	fi
}

search_bill(){
	read -p "Enter the Bill ID you Need to Check : " bill_id
	if grep "^$bill_id" bills.txt
	then 
		bill=$(grep "^$bill_id" bills.txt)
		cid=$(grep "^$bill_id" bills.txt | cut -d '|' -f2)
		date=$(grep "^$bill_id" bills.txt | cut -d '|' -f3)
		g_total=$(grep "^$bill_id" bills.txt | cut -d '|' -f4)
		
		#purchased Items
		echo "BILL ID       : $bill_id"
		echo "CUSTOMER ID   : $cid"
		echo "DATE          : $date"
		
		if grep "^$bill_id" bill_items.txt
		then 
		while IFS='|' read bid cid pid pname price qty total
		do
		    printf "%-15s %-8s %-8s %-10s\n" \
		    "$pname" "$price" "$qty" "$total"
		    
		done < <(grep "^$bill_id|" bill_items.txt)
		else
			echo "No Bills With this Bill ID"
		fi
	else
		echo ""
	fi
		
}
customer_purchase_history(){
	read -p "Enter the Customer ID : " cid
	if grep -iq "|$cid|" bills.txt
	then 
		printf "%-5s %-7s %-8s %-5s\n" \
		"BID" "CID" "Date" "Amount"

		grep -i "|$cid|" bills.txt
		read -p "Do you want to See The Product list of any Bill from adove (y/n): " choice
		if [ "$choice" = "y" ]
		then 
			search_bill
		else 
			echo "Thanks For Checking "
		fi
	else 
		echo "Customer Not Exists"
	fi

}

low_stock_report(){
	echo "========================================="
	echo "            Low Stock Report "
	echo "========================================="
	printf "PID        PNAME                STOCK\n"
	echo "-----------------------------------------"
	awk -F'|' '$4 < 10{ printf "%-10s %-20s %-10s\n", $1, $2, $4}' products.txt
	echo "========================================="
	
}

sales_report(){
	today=$(date '+%Y-%m-%d')
	while true
	do
		echo "Which Sales Report You Want"
		echo "1. Today"
		echo "2. All Days"
		echo "3. Specific Date"
		echo "4. Exit"
		read -p "Enter Your Option :" option 
		case $option in  
		1) 
			if grep -q "|$today|" bills.txt
			then 
				echo "========================================="
				echo "          Today's Sales Report"
				echo "========================================="
				awk -F'|' -v today="$today" '$3==today { 
					sum+=$4
					count++ 
					} 
					END {
				    	print "Bills       :", count+0
				    	print "Revenue     : ₹" sum+0
				    	}' bills.txt	
			else 
				echo "No Sales Record Found" 
			fi
			;;
		2)
			echo "========================================="
			echo "          All Days Sales Report"
			echo "========================================="
			awk -F'|' '{ 
				sum+=$4
				count++ } 
				END {
			    		print "Bills       :", count+0
			   		print "Revenue     : ₹" sum+0
			   	}' bills.txt
			;;
		
		3) 	
			echo "Specific Date Sales"
			read -p "Enter the Dtae you want to Search : " sdate
			
			if grep -q "|$sdate|" bills.txt
			then 
				echo "========================================="
				echo "          $sdate Sales Report"
				echo "========================================="
				awk -F'|' -v sdate="$sdate" '$3==sdate { 
					sum+=$4
					count++ } 
					END {
					    print "Bills       :", count+0
					    print "Revenue     : ₹" sum+0
					}' bills.txt	
			else 
				echo "No Sales Record Found on $sdate" 
			fi
			;;
		4) 	break ;;
		
		*)	echo "Invalid Arguement" ;;
		esac
		
		read -p "Press Enter to Continue ...."
	done

}


echo "Hello, Owner" 
echo "Which action you want to do Now Check the Options" 

while true
do
    echo "1. Product Management"
    echo "2. View Products"
    echo "3. View Customers"
    echo "4. Search Bill"
    echo "5. Customer Purchase History"
    echo "6. Low Stock Report"
    echo "7. Sales Report"
    echo "8. Exit"

    read -p "Choice : " choice

    case $choice in
        1) product_management ;;
        2) view_products ;;
        3) view_customers ;;
        4) search_bill ;;
        5) customer_purchase_history ;;
        6) low_stock_report ;;
        7) sales_report ;;
        8) exit ;;
        *) echo "Invalid Choice" ;;
    esac
    echo ""
    read -p "Press Enter To Continue...."
    echo ""
done
