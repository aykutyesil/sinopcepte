import { tabRoute } from "@/components/TabRoute";

const route = tabRoute("ilanlar");
export const generateMetadata = route.generateMetadata;
export default route.Page;
