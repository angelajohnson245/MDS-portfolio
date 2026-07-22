select product.maker
from Product 
join pc on product.model = pc.model
group by product.maker
having count(distinct product.model) >= 3;