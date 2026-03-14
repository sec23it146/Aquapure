-- Create nutrient_batches table
CREATE TABLE public.nutrient_batches (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  batch_id TEXT NOT NULL UNIQUE,
  batch_name TEXT NOT NULL,
  quantity TEXT NOT NULL,
  certification_date DATE NOT NULL,
  expiry_date DATE NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('verified', 'pending', 'failed')),
  tx_hash TEXT NOT NULL,
  block_number BIGINT NOT NULL,
  certifier TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Create transaction_history table
CREATE TABLE public.transaction_history (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  tx_id TEXT NOT NULL UNIQUE,
  tx_type TEXT NOT NULL,
  batch_id TEXT NOT NULL REFERENCES public.nutrient_batches(batch_id),
  timestamp TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
  tx_hash TEXT NOT NULL,
  gas_used TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('confirmed', 'pending', 'failed')),
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS on both tables
ALTER TABLE public.nutrient_batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transaction_history ENABLE ROW LEVEL SECURITY;

-- Create policies for public read access (blockchain data is public)
CREATE POLICY "Anyone can view nutrient batches"
ON public.nutrient_batches
FOR SELECT
USING (true);

CREATE POLICY "Anyone can view transaction history"
ON public.transaction_history
FOR SELECT
USING (true);

-- Create function to update timestamps
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SET search_path = public;

-- Create trigger for automatic timestamp updates
CREATE TRIGGER update_nutrient_batches_updated_at
BEFORE UPDATE ON public.nutrient_batches
FOR EACH ROW
EXECUTE FUNCTION public.update_updated_at_column();

-- Enable realtime for both tables
ALTER PUBLICATION supabase_realtime ADD TABLE public.nutrient_batches;
ALTER PUBLICATION supabase_realtime ADD TABLE public.transaction_history;

-- Insert initial batch data
INSERT INTO public.nutrient_batches (batch_id, batch_name, quantity, certification_date, expiry_date, status, tx_hash, block_number, certifier) VALUES
('NB-2024-001', 'Nitrogen Compound A', '2,500 kg', '2024-01-15', '2025-01-15', 'verified', '0x7a8f3b2c9d1e4f5a6b7c8d9e0f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a3e2d', 18234567, 'AgriCert Global'),
('NB-2024-002', 'Phosphate Mix B', '1,800 kg', '2024-01-18', '2025-01-18', 'verified', '0x9c4b7f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e7f1a', 18234890, 'EcoNutrient Labs'),
('NB-2024-003', 'Potassium Blend C', '3,200 kg', '2024-01-20', '2025-01-20', 'pending', '0x2d6e9b4c5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2c9b4c', 18235102, 'GreenCert Authority'),
('NB-2024-004', 'Organic Compost D', '5,000 kg', '2024-01-22', '2025-01-22', 'verified', '0x5f3a2c8e9d0a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c2c8e', 18235445, 'AgriCert Global'),
('NB-2024-005', 'Micronutrient Mix E', '800 kg', '2024-01-25', '2025-01-25', 'failed', '0x1b9d6a3f4c5b6a7c8d9e0f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c6a3f', 18235778, 'EcoNutrient Labs');

-- Insert initial transaction data
INSERT INTO public.transaction_history (tx_id, tx_type, batch_id, timestamp, tx_hash, gas_used, status) VALUES
('TX-001', 'Certification', 'NB-2024-004', '2024-01-22 14:32:15', '0x5f3a2c8e9d0a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c2c8e', '45,230', 'confirmed'),
('TX-002', 'Verification', 'NB-2024-003', '2024-01-20 09:15:42', '0x2d6e9b4c5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2c9b4c', '32,100', 'pending'),
('TX-003', 'Transfer', 'NB-2024-002', '2024-01-19 16:48:33', '0x8e2c4d7a9b0c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e4d7a', '28,450', 'confirmed'),
('TX-004', 'Certification', 'NB-2024-002', '2024-01-18 11:22:08', '0x9c4b7f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e7f1a', '44,890', 'confirmed'),
('TX-005', 'Rejection', 'NB-2024-005', '2024-01-25 08:05:19', '0x1b9d6a3f4c5b6a7c8d9e0f1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c6a3f', '21,340', 'confirmed');