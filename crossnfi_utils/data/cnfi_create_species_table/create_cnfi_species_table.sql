-- remove other kingdoms from col 
-- there are clashing geni names from the Animal kingdom
delete from cnfi.col_name_usage_import col
where not col.kingdom = 'Plantae'; 

-- fia

update cnfi.fia_species_list_import fsli
set scientific = fslc.correction
from cnfi.fia_species_list_corrections fslc
where fslc.fia_name = fsli.scientific and not fslc.correction is null;

-- variety exists online, but not in the datadump, since we only have the dump, 
-- we fall back on it. 
update cnfi.fia_species_list_import fsli
set scientific = 'Chrysolepis chrysophylla' 
where fsli.scientific = 'Chrysolepis chrysophylla var. chrysophylla';

alter table cnfi.fia_species_list_import 
    drop column if exists fia_code_2, 
    drop column if exists fia_code_3,
    drop column if exists fia_all_codes, 
    drop column if exists fia_name_2, 
    drop column if exists fia_name_3, 
    add column fia_code_2 integer, 
    add column fia_code_3 integer,
    add column fia_all_codes integer[],
    add column fia_name_2 text, 
    add column fia_name_3 text;

update cnfi.fia_species_list_import fsl 
	set fia_all_codes = m.agg
from (select fia_code, array_agg(fia_code) as agg 
      from cnfi.fia_species_list_import  group by fia_code) m
where m.fia_code = fsl.fia_code;

-- changes informed by later inspection of the tables
-- species merged 

-- Cordia obliqua and Cordia dichotoma
-- Cordia obliqua,Cordia dichotoma,6B2HR,https://www.catalogueoflife.org/data/taxon/6B2HR
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6737, fia_all_codes = '{6737, 6733}', fia_name_2 = 'Cordia obliqua'
where fsl.fia_code = 6733;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6737;

-- Nectandra patens and Nectandra coriacea
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 7936, fia_all_codes = '{7932, 7936}', fia_name_2 = 'Nectandra patens'
where fsl.fia_code = 7932;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 7936;

-- 'Diospyros discolor', 'Diospyros blancoi';
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6902, fia_all_codes = '{6900, 6902}', fia_name_2 = 'Diospyros discolor'
where fsl.fia_code = 6900;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6902;


-- 'Elaeocarpus floridanus','Elaeocarpus tonganus';
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6984, fia_all_codes = '{6977, 6984}', fia_name_2 = 'Elaecarpus tonganus'
where fsl.fia_code = 6977;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6984;


-- 'Elaeocarpus ulianus','Elaeocarpus graeffei';
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6978, fia_all_codes = '{6978, 6985}', fia_name_2 = 'Elaecarpus graeffei'
where fsl.fia_code = 6985;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6978;


-- 'Erythrina variegata var. orientalis', 'Erythrina variegata'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 7016, fia_all_codes = '{7015, 7016}', fia_name_2 = 'Erythrina variegata var. orientalis'
where fsl.fia_code = 7015;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 7016;

-- 'Citrus hystrix','Citrus macroptera'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6580, fia_all_codes = '{6580, 6579}', fia_name_2 = 'Citrus macroptera'
where fsl.fia_code = 6579;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6580;

-- 'Cestrum laurifolium','Cestrum diurnum'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6474, fia_all_codes = '{6475, 6474}', fia_name_2 = 'Cestrum diurnum'
where fsl.fia_code = 6475;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6474;

-- 'Artocarpus altilis','Artocarpus mariannensis'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6175, fia_all_codes = '{6171, 6175}', fia_name_2 = 'Artocarpus mariannensis'
where fsl.fia_code = 6171;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6175;

-- 'Cinnamomum montanum','Cinnamomum elongatum'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6559, fia_all_codes = '{6559, 6560}', fia_name_2 = 'Cinnamomum elongatum'
where fsl.fia_code = 6560;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6559;

-- 'Acacia koaia','Acacia koa'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6007, fia_all_codes = '{6006, 6007}', fia_name_2 = 'Acacia koaia'
where fsl.fia_code = 6006;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6007;

-- 'Betula platyphylla','Betula neoalaskana'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 5280, fia_all_codes = '{376, 5280}', fia_name_2 = 'Betula platyphylla'
where fsl.fia_code = 376;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 5280;

-- 'Premna obtusifolia','Premna serratifolia'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8307, fia_all_codes = '{8307, 8309}', fia_name_2 = 'Premna obtusifolia'
where fsl.fia_code = 8309;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 8307;

-- 'Myrcia fallax','Myrcia splendens'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 7888, fia_all_codes = '{7891, 7888}', fia_name_2 = 'Myrcia fallax'
where fsl.fia_code = 7891;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 7888;

-- 'Euodia ponapensis','Euodia nitida'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 7126, fia_all_codes = '{7126, 7124}', fia_name_2 = 'Euodia ponapensis'
where fsl.fia_code = 7124;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 7126;


-- 'Osmoxylon oliveri', 'Osmoxylon truncatum'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8022, fia_all_codes = '{718, 8022}', fia_name_2 = 'Osmoxylon oliveri' 
where fsl.fia_code = 718;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 8022;

-- 'Maytenus thompsonii','Maytenus palauica'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 715, fia_all_codes = '{715, 7700}', fia_name_2 = 'Maytenus palauica'  
where fsl.fia_code = 7700;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 715;

-- 'Securinega flexuosa', 'Flueggea flexuosa'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8583, fia_all_codes = '{7191, 8583}', fia_name_2 = 'Securinega flexuosa'  
where fsl.fia_code = 7191;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 8583;

-- 'Fagraea berteroana','Fagraea ksid'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 7142, fia_all_codes = '{7141, 7142}', fia_name_2 = 'Fagraea ksid'  
where fsl.fia_code = 7141;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 7142;

-- 'Dubautia reticulata','Dubautia montana'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6946, fia_all_codes = '{6946, 6957}', fia_name_2 =  'Dubautia montana'  
where fsl.fia_code = 6957;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6946;

-- 'Antidesma kusaiense','Antidesma excavatum'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6138, fia_all_codes = '{6138, 6134}', fia_name_2 =  'Antidesma kusaiense'  
where fsl.fia_code = 6134;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6138;

-- 'Rollinia deliciosa','Rollinia mucosa'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8480, fia_all_codes = '{8481,8480}', fia_name_2 =  'Rollinia deliciosa'  
where fsl.fia_code = 8481;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 8480;

-- 'Aglaia mariannensis', 'Aglaia ponapensis'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6044, fia_all_codes = '{6042, 6044}', fia_name_2 =  'Aglaia ponapensis'  
where fsl.fia_code = 6042;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6044;

-- 'Cinnamomum pedatinervium','Cinnamomum carolinense'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6557, fia_all_codes = '{6557, 6561}', fia_name_2 =  'Cinnamomum carolinense'  
where fsl.fia_code = 6561;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6557;

-- 'Atuna racemosa','Parinari laurina'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8104, fia_all_codes = '{8104, 6193}', fia_name_2 =  'Parinari laurina'  
where fsl.fia_code = 6193;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 8104;

-- 'Eugenia suzukii','Syzygium samarangense'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 7101, fia_all_codes = '{7101, 8704}', fia_name_2 =  'Eugenia suzukii'  
where fsl.fia_code = 8704;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 7101;

-- 'Stewartia koreana', 'Stewartia pseudocamellia'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8675, fia_all_codes = '{8675, 8677}', fia_name_2 =  'Stewartia koreana'  
where fsl.fia_code = 8677;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 8675;

-- 'Cyathea ponapeana','Cyathea lunulata'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6844, fia_all_codes = '{6840, 6844}', fia_name_2 =  'Cyathea ponapeana'  
where fsl.fia_code = 6840;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6844;

-- 'Quercus michauxii','Quercus prinus'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 832, fia_all_codes = '{825, 832}', fia_name_2 =  'Quercus prinus'  
where fsl.fia_code = 825;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 832;

-- 'Eugenia corozalensis','Psidium amplexicaule'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 7069, fia_all_codes = '{7069, 8354}', fia_name_2 =  'Eugenia corozalensis'  
where fsl.fia_code = 8354;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 7069;

-- 'Pongamia pinnata','Millettia pinnata'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 7831, fia_all_codes = '{7831, 8295}', fia_name_2 =  'Millettia pinnata'  
where fsl.fia_code = 8295;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 7831;

-- 'Polyscias macgillivrayi', 'Polyscias grandifolia'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8283, fia_all_codes = '{8285, 8283}', fia_name_2 =  'Polyscias grandifolia'  
where fsl.fia_code = 8285;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 8283;

-- Planchonella garberi","Planchonella linggensis
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8244, fia_all_codes = '{8242, 8244}', fia_name_2 =  'Planchonella linggensis'  
where fsl.fia_code = 8242;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 8244;

-- 'Pinus monophylla','Pinus monophylla var. fallax'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 143, fia_all_codes = '{133, 143}', fia_name_2 =  'Pinus monophylla var. fallax'  
where fsl.fia_code = 133;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 143;

-- {'Pandanus japensis','Pandanus macrojeanneretia','Pandanus aimiriikensis','Pandanus peliliuensis'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8053, fia_code_3 = 8054, fia_all_codes = '{8053, 8054, 8072, 8078}', 
	fia_name_2 =  'Pandanus japensis',   
	fia_name_3 = 'Pandanus aimiriikensis, Pandanus peliliuensis'
where fsl.fia_code = 8072;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code in (8053, 8054, 8078);


-- 'Myrsine emarginata','Myrsine lessertiana'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 7914, fia_all_codes = '{7914, 7922}', fia_name_2 =  'Myrsine emarginata'  
where fsl.fia_code = 7922;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 7914;

-- 'Melochia villosissima','Melochia villosissima var. compacta'
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 7770, fia_all_codes = '{7770, 7771}', fia_name_2 =  'Melochia villosissima var. compacta'  
where fsl.fia_code = 7771;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 7770;

-- "Horsfieldia amklaal","Horsfieldia irya / nunu"
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 7427, fia_all_codes = '{7427, 7429}', fia_name_2 =  'Horsfieldia amklaal'  
where fsl.fia_code = 7429;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 7427;


-- select * from cnfi.fia_species_list_import fsl 
--   where scientific in ('Myrcia splendens','Myrcia fallax');

-- select * from cnfi.species_prepare where match_col_id = '73S4K'


-- select match_col_id, array_agg(id), array_agg(scientificname)
-- from cnfi.species_prepare
-- igroup by match_col_id
-- having count(*) > 1;


-- taxa treated different by fia, and as same by COL, 
-- and where there is no COL synonym 
-- the matchu has been established for fia manually before
-- still theher should be only one row in the species list

-- Citrus sinensis, Citrus paradisi, Citrus aurantium
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6577, fia_code_3 = 6576, fia_all_codes = '{6574, 6576, 6577}', 
	fia_name_2 =  'Citrus sinensis',   
	fia_name_3 = 'Citrus paradisi'
where fsl.fia_code = 6574;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code in (6577, 6576);

-- Quercus sinuata, Quercus sinuata var. sinuata
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 808, fia_all_codes = '{808, 6799}', fia_name_2 =  'Quercus sinuata var. sinuata'  
 where fsl.fia_code = 6799;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 808;

-- Plumeria obtusa, Plumeria obtusa var. obtusa
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8269, fia_all_codes = '{8268, 8269}', fia_name_2 =  'Plumeria obtusa var. obtusa'  
 where fsl.fia_code = 8268;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 8269;

-- Platanus occidentalis, Platanus hybrida
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8253, fia_all_codes = '{731, 8253}', fia_name_2 =  'Platanus hybrida'  
 where fsl.fia_code = 731;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 8253;

-- Citrus aurantiifolia
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 6573, fia_all_codes = '{6572, 6573}', fia_name_2 =  'Citrus aurantiifolia'  
 where fsl.fia_code = 6572;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 6573;

-- Ponapea ledermanniana, Ptychococcus ledermannianus
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 8412, fia_all_codes = '{8412, 8293}', fia_name_2 =  'Ptychococcus ledermannianus'  
 where fsl.fia_code = 8293;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 8412;

-- Acer platanoides
update cnfi.fia_species_list_import fsl
	set fia_code_2 = 5157, fia_all_codes = '{320, 5157}', fia_name_2 =  'Acer platanoiedes × truncatum'  
 where fsl.fia_code = 320;
delete from cnfi.fia_species_list_import fsl where fsl.fia_code = 5157;


-- select * from cnfi.species_prepare where match_col_id = '4LTJV'


-- select * from cnfi.col_fia
-- where match_col_id in
--	(select match_col_id
--	from cnfi.col_fia
--	group by match_col_id
--	having count(*) > 1);


drop view if exists p23;
create view p23 as(select fsl.fia_code, fsl.scientific,  
	string_to_array(fsl.invalid_on_p2_3_import, ',')::int[] as p23_arr
from cnfi.fia_species_list_import fsl
where not fsl.invalid_on_p2_3_import  is null);


alter table cnfi.fia_species_list_import 
	drop column if exists p2_1,
	drop column if exists p2_2,
	drop column if exists p2_3,
	drop column if exists p2_4,
	drop column if exists p2_5,
	drop column if exists p2_6,
	drop column if exists p2_7,
	drop column if exists p2_8,
	drop column if exists p2_9,
	drop column if exists p2_10,
	drop column if exists island_only, 
	drop column if exists woodland,
	add column p2_1 boolean default false,
	add column p2_2 boolean default false,
	add column p2_3 boolean default false,
	add column p2_4 boolean default false,
	add column p2_5 boolean default false,
	add column p2_6 boolean default false,
	add column p2_7 boolean default false,
	add column p2_8 boolean default false,
	add column p2_9 boolean default false,
	add column p2_10 boolean default false,
	add column island_only boolean default false,
	add column woodland boolean default false;
	
	update cnfi.fia_species_list_import fsl
	set p2_1 = true
	from p23 
	where p23.fia_code = fsl.fia_code 
	and 1 = any (p23.p23_arr);

	update cnfi.fia_species_list_import fsl
	set p2_2 = true
	from p23 
	where p23.fia_code = fsl.fia_code 
	and 2 = any (p23.p23_arr);
	
	update cnfi.fia_species_list_import fsl
	set p2_3 = true
	from p23 
	where p23.fia_code = fsl.fia_code 
	and 3 = any (p23.p23_arr);
	
	update cnfi.fia_species_list_import fsl
	set p2_4 = true
	from p23 
	where p23.fia_code = fsl.fia_code 
	and 4 = any (p23.p23_arr);
	
	update cnfi.fia_species_list_import fsl
	set p2_5 = true
	from p23 
	where p23.fia_code = fsl.fia_code 
	and 5 = any (p23.p23_arr);
	
	update cnfi.fia_species_list_import fsl
	set p2_6 = true
	from p23 
	where p23.fia_code = fsl.fia_code 
	and 6 = any (p23.p23_arr);

	update cnfi.fia_species_list_import fsl
	set p2_7 = true
	from p23 
	where p23.fia_code = fsl.fia_code 
	and 7 = any (p23.p23_arr);
	
	update cnfi.fia_species_list_import fsl
	set p2_8 = true
	from p23 
	where p23.fia_code = fsl.fia_code 
	and 8 = any (p23.p23_arr);

	update cnfi.fia_species_list_import fsl
	set p2_9 = true
	from p23 
	where p23.fia_code = fsl.fia_code 
	and 9 = any (p23.p23_arr);

	update cnfi.fia_species_list_import fsl
	set p2_10 = true
	from p23 
	where p23.fia_code = fsl.fia_code 
	and 10 = any (p23.p23_arr);

	update cnfi.fia_species_list_import fsl
	set woodland = true
	where fsl.woodland_import = 'Y';
	
	update cnfi.fia_species_list_import fsl
	set island_only = true
	where fsl.island_only_import = 'Y';

-- identify missing matches 
-- ok if  NFI-only groups like 'other', which are not in COL
-- Phaleria nisidai has to be mapped manually as it is in COL XR but not in COL base
-- select *
-- from  cnfi.fia_species_list_import fsl 
-- left outer join cnfi.col_name_usage_import col
-- on col.scientificname = fsl.scientific  
-- where col.id is null;


	
-- bwi



update lookup.lookup_tree_species lts 
set genus = 'Ailanthus'
where genus = 'Ailantus';

update lookup.lookup_tree_species 
set genus = 'Frangula',  species = 'alnus'
where name_de = 'Gemeiner Faulbaum, Pulverholz';

alter table lookup.lookup_tree_species
  drop column if exists species2 cascade,
  drop column if exists scientific cascade,
  add column species2 text,
  add column scientific text;

update lookup.lookup_tree_species lts 
set species2 = lts.species 
where not species in ('(sonstige)', 'spec.');

update lookup.lookup_tree_species lts 
set species2 = regexp_replace(species2, '^x ', '× ')
where not species2 is null;

update lookup.lookup_tree_species lts 
set species2 = regexp_replace(species2, ' x ', ' × ')
where not species2 is null;

-- col datadump doesn't have the hybrid identifiers
update lookup.lookup_tree_species lts 
set species2 = 'balsamifera'
where species = 'maximoviczii x trichocarpa';

update lookup.lookup_tree_species lts 
set scientific = genus || ' ' || species2 
where not species2 is null;

update lookup.lookup_tree_species lts 
set scientific = genus 
where species2 is null;

update lookup.lookup_tree_species lts 
set scientific = 'other gymnosperm' 
where code in (99, 90, 930);

update lookup.lookup_tree_species lts 
set scientific = 'other angiosperm with long life expectancy' 
where code in (190, 199, 904) ;

update lookup.lookup_tree_species lts 
set scientific = 'other angiosperm with short life expectancy' 
where code in (290, 299) ;

update lookup.lookup_tree_species lts 
set scientific = 'other angiosperm' 
where code in (929) ;

update lookup.lookup_tree_species lts 
set scientific = 'gap' 
where code in (951, 950) ;

update lookup.lookup_tree_species lts 
set scientific = 'Alnus alnobetula subsp. alnobetula' 
where code in (213) ;

drop view if exists cnfi.bwi_agg;
create view cnfi.bwi_agg as 
	(select scientific, min(code) as newest_code, count(code) as cnt,
	array_agg(code) as all_codes
	 from lookup.lookup_tree_species lts 
     group by scientific);

drop table if exists cnfi.bwi_species;
create table cnfi.bwi_species as  
	(select lts.*, b.all_codes  
	 from lookup.lookup_tree_species lts
	 join cnfi.bwi_agg b
	 on b.newest_code = lts.code);

-- identify missing matches 
-- ok if  NFI-only groups like 'other', which are not in COL
-- select *
-- from  cnfi.bwi_species bs 
-- left outer join cnfi.col_name_usage_import col
-- on col.scientificname = bs.scientific 
-- where col.id is null;


-- ifn species
update cnfi.ifn_species s
set name = c.new_name
from cnfi.ifn_corrections c
where s.id = c.id;

-- identify missing matches
-- fine for anonymous groupings that are not in COL

-- select *
-- from cnfi.ifn_species t
-- left outer join cnfi.col_name_usage_import col
-- on col.scientificname = t."name"
-- where col.id is null;


-- identify and correct species, where IFN keeps several species, but COL only one, 
--    by the reason of taxonomic merger

alter table cnfi.ifn_species 
	drop column if exists id_2, 
	drop column if exists id_3, 
	drop column if exists ifn_all_codes,
	drop column if exists name_2,
	drop column if exists name_3, 
	drop column if exists region_2,
	drop column if exists region_3,
	add column id_2 integer, 
	add column id_3 integer,
	add column ifn_all_codes integer[], 
	add column name_2 text, 
	add column name_3 text, 
	add column region_2 text, 
	add column region_3 text;


update  cnfi.ifn_species t
	set ifn_all_codes = a.id_arr
	from  (select id, array_agg(id) as id_arr from cnfi.ifn_species group by id) a 
	where a.id = t.id;

-- the IFN in Navarra could want to refer to subspecies like Cytisus scoparius subsp. insularis
-- but the chosen names keep unclear which subspecies is meant by which name.  
update cnfi.ifn_species t 
	set id_2 = 5103 , id_3 = 8103, ifn_all_codes = '{1167, 8103, 5103}',
	name_2 = 'Sarothamnus vulgaris', name_3 = 'Sarothamnus scoparius', 
	region_2 = 'C.C.A.A. de Navarra, Galicia, Asturias y Cantabria', 
	region_3 = 'C.C.A.A. de Navarra, Galicia, Asturias y Cantabria'
	where id = 1167;
delete from cnfi.ifn_species where id in (5103, 8103);



-- -- 'Genista', 'Genistella', 'Teline' got merged
update cnfi.ifn_species t 
	set id_2 = 165, id_3 = 9104, ifn_all_codes = '{155, 165, 9104}',
		name_2 = 'Teline', name_3 = 'Genistella',
		region_2 = 'Nacional', 
		region_3 = 'C.C.A.A. de Navarra, Galicia, Asturias y Cantabria'
where  t.id = 155;
delete from cnfi.ifn_species where id in (165, 9104);

-- 'Genista tridentata','Chamaespartium tridentatum' are the same species (Genista tridentata)
update cnfi.ifn_species t 
	set id_2 = 4156, ifn_all_codes = '{136, 4156}',
		name_2 = 'Genista tridentata',		
		region_2 = 'C.C.A.A. de Navarra, Galicia, Asturias y Cantabria'
where  t.id = 136;
delete from cnfi.ifn_species where id in (4156);

-- Halimium, Cistus, Helianthemum got merged into Cistus but Halimium is Nacional, 
-- will later be called Cistus by COL
update cnfi.ifn_species t 
	set id_2 = 101, id_3 = 142, ifn_all_codes = '{101, 117, 142}',
		name_2 = 'Cistus',		
		name_3 = 'Helianthemum',
		region_2 = 'C.C.A.A. de Navarra, Galicia, Asturias y Cantabria',
		region_3 = 'Nacional'
where  t.id = 117;
delete from cnfi.ifn_species where id in (101, 142);



-- select match_col_id, array_agg(id), array_agg(scientificname)
-- from cnfi.species_prepare
-- group by match_col_id
-- having count(*) > 1;

-- species for which the IFN keeps several identities and COL only one,  
-- and the reason being  for special treatment in some provinces 

-- Cytisus oromediterraneus 
update cnfi.ifn_species t 
	set id_2 = 5155, ifn_all_codes = '{4167, 5155}', 
	   region_2 =  'C.C.A.A. de Navarra, Galicia, Asturias y Cantabria'
where id = 4167;
delete from cnfi.ifn_species where id = 5155;

-- Prunus mahaleb
update cnfi.ifn_species t 
	set id_2 = 148, ifn_all_codes = '{1095, 148}', 
	region_2 =  'C.C.A.A. de Navarra, Galicia, Asturias y Cantabria'
where id = 1095;
delete from cnfi.ifn_species where id = 148;

-- Lonicera pyrenaica
update cnfi.ifn_species t 
	set id_2 = 4144, ifn_all_codes = '{4144, 2507}',
	region_2 =  'C.C.A.A. de Navarra, Galicia, Asturias y Cantabria'
where id = 2507;
delete from cnfi.ifn_species where id = 4144;

-- Erica spoparia
update cnfi.ifn_species t 
	set id_2 = 6102, ifn_all_codes = '{283, 6102}'
where id =  283;
delete from cnfi.ifn_species where id = 6102;

-- Erica arborea
update cnfi.ifn_species t 
	set id_2 = 1102, ifn_all_codes = '{83, 1102}'
where id = 83;
delete from cnfi.ifn_species where id = 1102;

-- Buxus balearica 
update cnfi.ifn_species t 
	set id_2 = 2910, ifn_all_codes = '{9071, 2910}',
	region_2 =  'Comunidad autónoma de Murcia'
where id = 9071;
delete from cnfi.ifn_species where id = 2910;

-- Emerus major
update cnfi.ifn_species t 
	set id_2 = 2506, id_3 = 8005, ifn_all_codes = '{1704, 2506, 8005}',
	region_2 =  'Provincia de Lérida/Lleida', 
	region_3 =  'Provincia de Barcelona'
where id = 1704;
delete from cnfi.ifn_species where id in (2506, 8005);

-- Rhododendron ferrugineum
update cnfi.ifn_species t 
	set id_2 = 2509, id_3 = 8010, ifn_all_codes = '{1709, 2509, 8010}',
	region_2 =  'Provincia de Lérida/Lleida', 
	region_3 =  'Provincia de Barcelona'
where id = 1709;
delete from cnfi.ifn_species where id in (2509, 8010);

-- Medicago arborea
update cnfi.ifn_species t 
	set id_2 = 1706, id_3 = 8007, ifn_all_codes = '{145, 1707, 8007}',
	region_2 =  'Provincia de Gerona/Girona', 
	region_3 =  'Provincia de Barcelona'
where id = 145;
delete from cnfi.ifn_species where id in (1706, 8007);


-- Rhamnus alaternus
update cnfi.ifn_species t 
	set id_2 = 400, ifn_all_codes = '{400, 6122}',
	region_2 =  'C.C.A.A. de Navarra, Galicia, Asturias y Cantabria'
where id = 6122;
delete from cnfi.ifn_species where id = 400;

-- Linum sffruticosum
update cnfi.ifn_species t 
	set id_2 = 9284, ifn_all_codes = '{9262, 9284}',
	region_2 =  'Comunidad autónoma de Madrid'
where id = 9262;
delete from cnfi.ifn_species where id = 9284;

-- Echinospartum horridum
update cnfi.ifn_species t 
	set id_2 = 9006, ifn_all_codes = '{2505, 9006}',
	region_2 =  'Provincia de Taragona'
where id = 2505;
delete from cnfi.ifn_species where id = 9006;

-- Quercus ilex
update cnfi.ifn_species t 
	set id_2 = 245, ifn_all_codes = '{45, 245}'
where id = 45;
delete from cnfi.ifn_species where id = 245;


-- select * from cnfi.col_ifn
-- where match_col_id in
--	(select match_col_id
--	from cnfi.col_ifn
--	group by match_col_id
--	having count(*) > 1)
--	order by match_col_id;


-- create a cnfi species table

drop table if exists cnfi.col_fia cascade;
create table cnfi.col_fia as
(select col.id as fia_col_id, fsl.scientific as fia_scientific,
	fsl.fia_code,  fsl.fia_all_codes, fsl.fia_code_2, fsl.fia_name_2, 
	fsl.fia_code_3, fsl.fia_name_3, fsl.common_name as fia_common_name, 
	fsl.genus as fia_genus, fsl.species as fia_species, 
	fsl.variety as fia_variety, fsl.subspecies as fia_subpspecies,
	fsl.plants_code as fia_plants_code, fsl.p2_1 as fia_p2_1, fsl.p2_2 as fia_p2_2,
	fsl.p2_3 as fia_p2_3,  fsl.p2_4 as fia_p2_4, fsl.p2_5 as fia_p2_5, 
	fsl.p2_6 as fia_p2_6, fsl.p2_7 as fia_p2_7, fsl.p2_8 as fia_p2_8,  
	fsl.p2_9 as fia_p2_9, fsl.p2_10 as fia_p2_10, 
	fsl.woodland as fia_woodland, fsl.island_only as fia_island_only	
from cnfi.col_name_usage_import col
join cnfi.fia_species_list_import fsl
on fsl.scientific = col.scientificname
where col.status  in ('accepted', 'synonym'));


drop table if exists cnfi.col_bwi cascade;
create table cnfi.col_bwi as 
(select col.id as bwi_col_id, bwi.scientific as bwi_scientific, 
	bwi.code as bwi_code, bwi.name_de as bwi_name_de, 
	bwi.name_en as bwi_name_en, bwi.taxonomy_order as bwi_taxonomy_order, 
	bwi.height_group as bwi_height_group, bwi.genus as bwi_genus, 
	bwi.species2 as bwi_species, bwi.all_codes as bwi_all_codes
from cnfi.bwi_species bwi
join cnfi.col_name_usage_import col 
on col.scientificname = bwi.scientific
where col.status  in ('accepted', 'synonym'));



drop table if exists cnfi.col_ifn cascade;
create table cnfi.col_ifn as
    (select col.id as ifn_col_id, 
	   ifn."name" as ifn_scientific, ifn.id as ifn_code,
	   ifn.ifn_all_codes, ifn.id_2 as ifn_code_2, ifn.region_2 as ifn_region_2,
	   ifn.id_3 as ifn_code_3, ifn.region_3 as ifn_region_3,
       ifn.tree as ifn_tree, ifn.valid_region as ifn_valid_region, 
       ifn."source" as ifn_source
    from cnfi.ifn_species ifn
    join cnfi.col_name_usage_import col
    on col.scientificname = ifn."name"
    where col.status  in ('accepted', 'synonym')); 

drop table if exists cnfi.col_ids;
create table cnfi.col_ids as
 ((select bwi_col_id as id,  bwi_scientific as scientific from cnfi.col_bwi)
  union
 (select fia_col_id as id, fia_scientific as scientific from cnfi.col_fia)
  union
 (select ifn_col_id as id, ifn_scientific as scientific from cnfi.col_ifn));
 

 drop table if exists cnfi.species_prepare cascade;
 create table cnfi.species_prepare as 
   (select *
 	from cnfi.col_name_usage_import col 
 	where id in (select id from cnfi.col_ids));
 
-- identify and drop synonyms referring to some species, 
-- whose name is used by another species. 
-- eg, if Abies alba is used as a  synonym of Picea glauca 
drop view if exists cnfi.species_synonyms;
 create view cnfi.species_synonyms as
    (select s.id, s.scientificname as synonym, s.authorship, s.species, s.genus, s.rank
     from cnfi.species_prepare s
     where s.status = 'synonym');
      
delete FROM cnfi.species_prepare
  where id in  (select syn.id
from (select * from cnfi.species_synonyms where not species = synonym) syn
join (select * from cnfi.col_name_usage_import k 
      where k.species is null and status = 'accepted') s  
on syn.synonym = s.scientificname);

-- the same applies for genus

delete from cnfi.species_prepare 
where id in (select syn.id
from (select * from cnfi.species_synonyms where rank = 'genus' and not genus = synonym) syn
join (select * from cnfi.col_name_usage_import k 
      where k.genus is null and status = 'accepted' 
      and k.rank = 'genus') s  
on syn.synonym = s.scientificname);

-- delete synonyms that refer to a same named species, just with a different author
delete from cnfi.species_prepare 
     where id in
    (select syn.id
     from (select * from cnfi.species_synonyms where species = synonym) syn
     join (select * from cnfi.col_name_usage_import k 
           where k.species is null and status = 'accepted') s  
     on syn.synonym = s.scientificname);

delete from cnfi.species_prepare
where id in 
	(select syn.id  
     from (select * from cnfi.species_synonyms where genus = synonym and rank = 'genus') syn
     join (select * from cnfi.col_name_usage_import k 
           where k.species is null and status = 'accepted') s  
     on syn.synonym = s.scientificname);



-- we create in id field for matching the NFI species with a COL species
alter table cnfi.species_prepare
    drop column if exists match_col_id, 
 	add column match_col_id text;

-- synonyms have the species they are a synonym of in the field `parentid`
update cnfi.species_prepare
	set match_col_id = parentid
where status = 'synonym';

update cnfi.species_prepare
	set match_col_id = id
where match_col_id is null;
	 


-- corrections informed by looking at the resulting tables: 

-- two same named synonyms pointing to a third different name
-- delete one instance: 
-- Sorbus torminalis
delete from cnfi.species_prepare where id = '9KMMS'; -- Pleomele hawassensis
delete from cnfi.species_prepare where id = '4YBPZ'; -- Sorbus torminalis 
delete from cnfi.species_prepare where id = 'KZZFR'; -- cupressus macrocarpa
delete from cnfi.species_prepare where id = '4M7NV'; -- Pouteria multiflora
delete from cnfi.species_prepare where id = '458FR'; -- Myrica rivas-martinezii 
delete from cnfi.species_prepare where id = '5KLVZ'; -- Populus balsamifera subsp. trichocarpa
delete from cnfi.species_prepare where id = '6LV94'; -- Hibiscus permabucensis
delete from cnfi.species_prepare where id = '8KG4';  -- Abies shastensis
delete from cnfi.species_prepare where id = '5RTYX'; -- Tilia americana var caroliniana 
delete from cnfi.species_prepare where id = '6XKBJ'; -- Santalum salicifolium
delete from cnfi.species_prepare where id = '8PQQ';  -- Acacia nilotica
delete from cnfi.species_prepare where id = '8P8Q';  -- Acacia farnesiana
delete from cnfi.species_prepare where id = '7FK57'; -- Vavcea pauciflora
delete from cnfi.species_prepare where id = '5YVHF'; -- Cinnamonum camphora


select match_col_id, array_agg(id), array_agg(scientificname)
from cnfi.species_prepare
group by match_col_id
having count(*) > 1;

-- delete the previously identified cases from the NFI base tables
delete from cnfi.col_bwi where bwi_col_id not in (select id from cnfi.species_prepare);  
delete from cnfi.col_fia where fia_col_id not in (select id from cnfi.species_prepare);
delete from cnfi.col_ifn where ifn_col_id not in (select id from cnfi.species_prepare);  


alter table cnfi.col_bwi
    drop column if exists match_col_id_bwi, 
 	add column match_col_id_bwi text;

update cnfi.col_bwi b
    set match_col_id_bwi = p.match_col_id
from cnfi.species_prepare p
where b.bwi_col_id = p.id;

-- iselect * from cnfi.col_bwi
-- where match_col_id_bwi in
--	(select match_col_id_bwi
--	from cnfi.col_bwi
--	group by match_col_id_bwi
--	having count(*) > 1);

alter table cnfi.col_fia
    drop column if exists match_col_id_fia, 
 	add column match_col_id_fia text;

update cnfi.col_fia b
    set match_col_id_fia = p.match_col_id
from cnfi.species_prepare p
where b.fia_col_id = p.id;

-- taxa treated different by fia, and as same by COL, (or only different in unavailable COL-XR)
-- should be resolved by now    
-- select * from cnfi.col_fia
-- where match_col_id_fia in
--	(select match_col_id_fia
--	from cnfi.col_fia
--	group by match_col_id_fia
--	having count(*) > 1);

alter table cnfi.col_ifn
    drop column if exists match_col_id_ifn, 
 	add column match_col_id_ifn text;

update cnfi.col_ifn b
    set match_col_id_ifn = p.match_col_id
from cnfi.species_prepare p
where b.ifn_col_id = p.id;

-- should be resolved
-- select * from cnfi.col_ifn
-- where match_col_id_ifn in
--	(select match_col_id_ifn
--	from cnfi.col_ifn
--	group by match_col_id_ifn
--	having count(*) > 1)
--	order by match_col_id_ifn;



drop table if exists cnfi.species cascade;
create table cnfi.species as
(select cid.id, col.scientificname,  col.authorship, col.rank, col.status, col.species, 
	col.specificepithet, col.infraspecificepithet, col.cultivarepithet,col.section, 
	col.subgenus, col.genus, col.subtribe, col.tribe, col.subfamily, 
	col.family, col.superfamily, col.suborder, col.order_, col.subclass, 
	col.class, col.subphylum, col.phylum, col.kingdom, col.taxgroup,
	cbwi.*, cfia.*, cifn.*
	from (select match_col_id as id from cnfi.species_prepare) cid
	left outer join cnfi.col_fia cfia
	on cid.id = cfia.match_col_id_fia
	left outer join cnfi.col_ifn cifn
	on cid.id = cifn.match_col_id_ifn
	left outer join cnfi.col_bwi cbwi
	on cid.id = cbwi.match_col_id_bwi
	join cnfi.col_name_usage_import col
	on cid.id = col.id );
	
select * from cnfi.species;

alter table cnfi.species
	drop column if exists bwi_col_id,
	drop column if exists fia_col_id,
	drop column if exists ifn_col_id,
    drop column if exists match_col_id_bwi, 
    drop column if exists match_col_id_fia, 
    drop column if exists match_col_id_ifn;

drop table if exists cnfi.species_prepare cascade; 
drop table if exists cnfi.col_bwi cascade;
drop table if exists cnfi.col_fia cascade;
drop table if exists cnfi.col_ifn cascade;
drop table if exists cnfi.col_ids cascade;
drop view  if exists cnfi.bwi_agg cascade;
drop table if exists cnfi.fia_species_list_corrections cascade;
drop table if exists cnfi.ifn_corrections cascade;

-- catalogue of life vernacular names

drop view if exists cnfi.col_names;
create view cnfi.col_names as
(select cvn.id, cvn.language,  count(*), array_agg(cvn.name) as name_arr
from cnfi.col_vernacular_names cvn
where language in ('ale', 'arg', 'ast', 'aze', 'bel', 
'bos', 'bla', 'bul', 'ceb', 'ces', 'chp', 'chr', 'chy', 'cos', 'cre', 
 'dak', 'dan', 'del', 'deu', 'dsb', 
'eng', 'ell', 'est', 'fil', 'fin', 'ind', 
'ipk', 'isl', 'iku', 'fin', 'fra', 'gle', 'gsw',   
'hin', 'hup', 'haw',  'hrv', ' hun', 'isl', 'ita', 'jpn',
'kal', 'kat', 'kor', 'krl', 'kur', 'lad', 'lav', 'lit', 
'ltz', 'mic', 'mkd', 'mlt', 'msa', 'nav', 'nld', 'nor', 'osa'
'pol', 'por', 'rom', 'ron', 'rus', 'slk', 
'slv', 'srp', 'spa', 'sqi', 'swe', 'ukr', 'tah', 'tam', 'tgl', 'tur',
'ton', 'zho')
group by cvn.id, language);

drop view if exists cnfi.spanish_name;
create view cnfi.spanish_name as
(select  n.id, s.scientificname, n.name_arr[1] as ifn_common_name
from cnfi.col_names n
join cnfi.species s
on s.id = n.id 
where n."language" = 'spa');


alter table cnfi.species 
	drop column if exists ifn_common_name, 
	add column ifn_common_name text;

update cnfi.species s 
	set ifn_common_name = n.ifn_common_name 
from cnfi.spanish_name n
where n.id = s.id;

drop view if exists cnfi.spanish_name;

-- delete identical rows
delete  from cnfi.species 
where ctid not in (select min(ctid)
from cnfi.species s
group by s.*);

-- add primary key constraint 
ALTER TABLE cnfi.species
ADD PRIMARY KEY (id);

-- drop unused columns
alter table cnfi.species
	drop column if exists match_col_id_bwi, 
	drop column if exists match_col_id_fia,
	drop column if exists match_col_id_ifn; 
	
	



