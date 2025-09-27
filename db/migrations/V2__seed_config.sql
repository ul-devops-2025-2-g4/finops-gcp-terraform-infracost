INSERT INTO service_config (key, value) VALUES
('app.name', 'izipay-finops-app'),
('billing.cost_center', 'CC-0001')
ON CONFLICT (key) DO NOTHING;
