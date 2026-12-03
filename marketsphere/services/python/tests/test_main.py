from fastapi.testclient import TestClient
from app.main import app
client=TestClient(app)
def test_pricing_math():
    r=client.post('/pricing/quote',json={'unit_price_cents':10000,'commission_percent':10,'promotion_percent':20})
    assert r.status_code==200 and r.json()['discounted_cents']==8000 and r.json()['seller_net_cents']==7200
def test_feed_dedup_and_normalize():
    r=client.post('/feeds/normalize',json=[{'external_id':'a','title':'  Red   Mug ','price_cents':100},{'external_id':'a','title':'duplicate','price_cents':200}])
    assert r.json()['accepted']==1 and r.json()['items'][0]['title']=='Red Mug'
def test_cold_start_recommendation():
    assert client.get('/recommendations/demo').json()['strategy']=='popular_fallback'
