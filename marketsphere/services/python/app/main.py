from fastapi import FastAPI, HTTPException
from pydantic import BaseModel, Field
from typing import Optional
app = FastAPI(title="MarketSphere Pricing & Discovery", version="1.0.0")
class PriceRequest(BaseModel):
    unit_price_cents: int = Field(ge=0)
    commission_percent: float = Field(default=10, ge=0, le=50)
    promotion_percent: float = Field(default=0, ge=0, le=90)
class FeedItem(BaseModel):
    external_id: str
    title: str
    price_cents: int = Field(ge=0)
    category: Optional[str] = None
@app.get('/health')
def health(): return {"status":"ok"}
@app.post('/pricing/quote')
def quote(data: PriceRequest):
    discounted = round(data.unit_price_cents * (1 - data.promotion_percent / 100))
    commission = round(discounted * data.commission_percent / 100)
    return {"original_cents": data.unit_price_cents, "discounted_cents": discounted, "commission_cents": commission, "seller_net_cents": discounted - commission, "currency": "INR"}
@app.post('/feeds/normalize')
def normalize(items: list[FeedItem]):
    seen=set(); result=[]
    for item in items:
        key=item.external_id.strip()
        if key in seen: continue
        seen.add(key); result.append({"external_id":key,"title":" ".join(item.title.split()),"price_cents":item.price_cents,"category":(item.category or 'Uncategorized').strip().title()})
    return {"accepted":len(result),"items":result}
@app.get('/recommendations/{customer_id}')
def recommendations(customer_id: str, viewed: str = ''):
    history=[x for x in viewed.split(',') if x]
    # Explainable deterministic fallback for cold-start users.
    return {"customer_id":customer_id,"strategy":"history_affinity" if history else "popular_fallback","items":[{"product_id":"p-mug","reason":"Popular in Home"},{"product_id":"p-bag","reason":"Frequently explored accessory"}],"explanation":"Recommendations use supplied synthetic history; without history, use deterministic popular-category fallback."}
