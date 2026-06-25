#!/bin/bash 
echo "Hello, Welcome To our Shop"
add_customer() {
	
	read -p "Enter Your Name : " name
	read -p "Enter Your Number : " number
	read -p "Enter Your City : " city 
	if [ ! -s customers.txt ]
	then 
		id="C001"
	else 
		last_id=$(tail -1 customers.txt |  cut -d'|' -f1 | tr -d 'C')
		tid=$((10#$last_id + 1))
		id=$(printf "C%03d" "$tid")
		
		if echo "$id|$name|$number|$city" >> customers.txt
		then 
			echo "Customer Added"
			echo "Details : $id|$name|$number|$city"
			
		fi
	fi
	
}

product_list(){
	awk -F'|' '
	BEGIN {
	printf "%-8s %-20s %10s\n", "PID","PNAME","PRICE"}
	{
		printf "%-8s %-20s %10s \n", $1, $2, $3
	}' products.txt
}

preview_bill(){
	echo "=============================================="
        echo "                BILL PREVIEW"
	echo "=============================================="
	num=1
	grand_total=0
	while IFS="|" read pid pname price qty total
	do
	    echo "$num.   $pname  x $qty  = ₹$total"
	    num=$(( num + 1 ))
	    grand_total=$(($grand_total + $total))
	done < "$tmp_bill"

	echo "=============================================="
	echo "Grand Total : ₹$grand_total"
	echo "=============================================="

}

generate_bill_id(){

	if [ ! -s bills.txt ]
	    then
		echo "B001"
		return
	else
		old_bill_id=$(tail -1 bills.txt | cut -d'|' -f1 | tr -d 'B')
		bill_id_cal=$((10#$old_bill_id + 1))
		bill_id=$(printf "B%03d" "$bill_id_cal")
		echo "$bill_id"
	fi
}


save_bill(){
	bill_id=$(generate_bill_id)
	date=$(date '+%Y-%m-%d')
	echo "$bill_id|$cid|$date|$grand_total" >> bills.txt
	while IFS='|' read pid pname price qty total
		do
		    line_total=$((price * qty))
		    echo "$bill_id|$pid|$pname|$price|$qty|$line_total" >> bill_items.txt
	done < "$tmp_bill"
	
	echo "======================================"
	echo "              BILL"
	echo "======================================"
	num=1
	while IFS="|" read pid pname price qty total
	do
	    echo "$num $pname  x $qty  = ₹$total"
	    num=$(( num + 1 ))
	done < "$tmp_bill"

	echo "======================================"
	echo "Grand Total : ₹$grand_total"
	echo "======================================"
	
	while IFS="|" read pid pname price qty total
	
	do	
	   	product=$(grep "^$pid|" products.txt)
	   	stock=$(echo "$product" | cut -d'|' -f4)
	    	new_stock=$((stock - qty))
	        
		awk -F'|' -v pid="$pid" -v stock="$new_stock" '
		BEGIN { OFS="|" }

		$1==pid {
		    $4=stock
		}

		{
		    print
		}
		' products.txt > temp.txt
		
		mv temp.txt products.txt
		

	done < "$tmp_bill"
	rm -f "$tmp_bill"
}

edit_quantity(){
	echo "======================================"
	echo "       EDIT YOUR SELECTED ITEMS"
	echo "======================================"
	
	read -p "Enter the Item Number You want to edit : " item_num 
	read -p "Enter the Number of Quantity to edit :  " quantity
	awk -F'|' -v row="$item_num" -v qty="$quantity" '
	BEGIN{ OFS="|"}
	NR==row {
		#"$pid|$pname|$price|$qty|$line_total" >> "$tmp_bill"
		$4=qty
		$5=$3*qty
	}
	{
		print 
	}' "$tmp_bill" > temp.txt
	mv temp.txt "$tmp_bill"
}

remove_item(){
	while true
	do 
		read -p "Enter The Item Number you want to remove : " item_num 
		awk -F'|' -v row=$item_num '
		BEGIN { OFS="|"}
		NR!=row{
			print	
		}' "$tmp_bill" > temp.txt
		mv temp.txt  "$tmp_bill"
		preview_bill
		read -p "Is your Products are okay Now (y/n) : " choice
		if [ "$choice" == "y" ] || [ "$choice" == "Y" ]
		then 
			break 
		fi 
	done 
}

purchase_history(){
	read -p "Enter Your Customer ID : " cid
	if grep -iq "^$cid|" customers.txt
	then 	
		if grep -iq "|$cid|" bills.txt
		then
			
			echo "========================================="
			echo "         PURCHASE HISTORY"
			echo "========================================="
			grep -i "|$cid|" bills.txt | awk -F'|' '
			BEGIN { printf "%-8s %-15s %-5s \n", "Bill ID", "Date", "Total" }
			{
				printf "%-8s %-15s %-5s \n", $1, $3, $4
			}
			'
			echo "========================================="
			
			read -p "Do you want to check any specific bill Info (y/n) : " option 
			if [ $option = "y" ] || [ $option = "Y" ]
			then 
				read -p "Enter Bill ID to get further info : " bid
				if grep -iq "^$bid" bill_items.txt
				then 
					#B006|P001|rice|50|10|500
					echo "======================================================"
					echo "              BILL DETAILS"
					echo "======================================================"
					grep -i "^$bid" bill_items.txt | awk -F'|' -v bid=$bid '
					BEGIN {
						printf "Purchase List of %s \n", bid
						printf "%-10s %-20s %-8s %-8s %-8s \n", "PID", "PNAME", "PRICE", "QTY", "TOTAL"						
					}
					{
						printf "%-10s %-20s %-8s %-8s %-8s \n", $2, $3, $4, $5, $6
					} '
					echo "======================================================"
				else 
					echo "Couldn't find any information"
				fi
			fi
		else 
			echo "No Bills recorded based on this Customer ID"
		fi
	else 
		echo "No Customer with this ID" 
	fi
}

generate_bill (){
	read -p "Enter You Customer ID : " cid
	
	if  grep -iq "^$cid" customers.txt 
	then 
		cname=$(grep -i "^$cid" customers.txt | cut -d '|' -f2 )
		    echo "===================================="
		    echo "Welcome $cname"
		    echo "Happy Shopping"
		    echo "===================================="
		    sleep 3
	else 
		add_customer 
		cid=$id
	fi
	echo "=================================================="	
	echo "               OUR PRODUCTS LIST "
	echo "=================================================="
	product_list
	
	echo ""
	echo "    Which Products You Need "
	echo "-------------------------------"
	grand_total=0
	i=0
	tmp_bill=$(mktemp)
	while true
	do 
	
		read -p "Enter the product name you need : " pname
		
		if grep -iq "|$pname|" products.txt
		then 
			product=$(grep -i "|$pname|" products.txt)
			price=$(echo "$product" | cut -d'|' -f3)
			pid=$(echo "$product" | cut -d'|' -f1)
			stock=$(echo "$product" | cut -d'|' -f4)
			echo "Price: $price"
			echo "Stock: $stock"

			read -p "Enter The quantity of $pname : " qty
			
			if [ "$qty" -gt "$stock" ]
			then 
				echo "Insufficient Stock"
				echo "$pname - Available Quantity : $stock"
				continue
			fi
			
			line_total=$((price * qty))
			grand_total=$((grand_total + line_total))
			i=$((i + 1))
			#echo "$pname ~ $qty * $price = $line_total" >> "$tmp_bill"	
			echo "$pid|$pname|$price|$qty|$line_total" >> "$tmp_bill"
			
			read -p "Search Another Product (y/n) :" option
			
			if [ "$option" = "n" ]
			then 
				break
			fi
		else 
			echo "Product Not Exist
			 Check Spelling"
		fi
	done
	preview_bill
	
	while true
	do
		echo "1. Confirm Bill"
	   	echo "2. Edit Quantity"
	   	echo "3. Remove Item"
	   	echo "4. Cancel"
		read -p "Enter Choice : " bill_choice
		
		case $bill_choice in 
		1) break
		;;
		2)
			edit_quantity
			preview_bill
		;;
		3)
			remove_item
			preview_bill
		;;
		4)	
			echo "Billing cancelled By the user"
			rm -f "$tmp_bill"
			return
		;;
		*)      echo "Invalid Arguement !!"
		;;
		
		esac
	done
	save_bill
		
}



while true
	do
	
	echo "Options available for Customers"
	printf "\t1. New Customer Registration
	2. Check Products List
	3. Buy Products
	4. My Purchase History 
	5. Exit
	\n "
	read -p "Enter any option From The above List :" option 
	
	case $option in 
	
	1) add_customer
	;;
	2) product_list
	;;
	3) generate_bill
	;;
	4) purchase_history
	;;
	5) break
	;;
	*) echo "Invalid Arguement"
	;;
	
	esac
done
