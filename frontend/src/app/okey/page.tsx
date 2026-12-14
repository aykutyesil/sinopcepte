import { tabRoute } from "@/components/TabRoute";

const route = tabRoute("oyunlar");
export const generateMetadata = route.generateMetadata;
export default route.Page;
