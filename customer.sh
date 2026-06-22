#!/bin/bash
touch customers.txt products.txt bills.txt bill_items.txt
echo "Hello, Welcome To our Shop"
add_customer() {
	read -p "Enter Your ID Name Number City :" id name number city  
	if echo "$id|$name|$number|$city" >> customers.txt
	then 
		echo " Customer Added
		       Details : $id|$name|$number|$city"
		
	fi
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
generate_bill_id

save_bill(){

    bill_id=$(generate_bill_id)

    date=$(date "+%Y-%m-%d")

    echo "$bill_id|$cid|$date|$grand_total" >> bills.txt
    echo "Bill ID     : $bill_id"
    echo "Customer ID : $cid"
    echo "Date        : $date"
    echo "Grand Total : $grand_total"
    while IFS='|' read pid pname price qty total
    do 
    	echo "$bill_id|$pid|$pname|$price|$qty|$line_total" >> bill_items.txt
    done < "$tmp_bill"	

}

generate_bill (){
	read -p "Enter You Customer ID : " cid
	if  grep -iq "^$cid" customers.txt 
	then 
		echo "Customer Exists Continue Billing"
	else 
		add_customer 
	fi
	
	echo "Which Products You Need
------------------------------"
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
			
			if [ $qty -gt $stock ]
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
	echo
	echo "======================================"
	echo "              BILL"
	echo "======================================"

	while IFS="|" read pid pname price qty total
	do
	    echo "$pname  x $qty  = ₹$total"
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

	
}
generate_bill 






